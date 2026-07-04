#!/bin/bash
# StumpWM user setup — run as kevin (NOT root)
# Builds StumpWM from source, installs Quicklisp, stumpwm-contrib
set -euo pipefail

# ===========================================
# Quicklisp
# ===========================================
echo "==> Installing Quicklisp"
if [ ! -f ~/quicklisp/setup.lisp ]; then
  curl -o /tmp/quicklisp.lisp https://beta.quicklisp.org/quicklisp.lisp
  sbcl --non-interactive \
    --load /tmp/quicklisp.lisp \
    --eval '(quicklisp-quickstart:install)' \
    --eval '(ql:add-to-init-file)'
  rm /tmp/quicklisp.lisp
else
  echo "    Quicklisp already installed"
fi

# ===========================================
# Build StumpWM from source
# ===========================================
echo "==> Building StumpWM from source"
BUILD_DIR="$HOME/build/stumpwm"

if [ ! -d "$BUILD_DIR" ]; then
  git clone https://github.com/stumpwm/stumpwm.git "$BUILD_DIR"
else
  cd "$BUILD_DIR" && git pull && cd -
fi

cd "$BUILD_DIR"
./autogen.sh
./configure
make

echo "==> Installing StumpWM (needs sudo)"
sudo make install

cd "$HOME"

# ===========================================
# Common Lisp dependencies
# ===========================================
echo "==> Installing Common Lisp dependencies"
sbcl --non-interactive \
  --load ~/quicklisp/setup.lisp \
  --eval '(ql:quickload (list "clx-truetype" "slynk" "zpng" "xembed"))' \
  --eval '(quit)'

# ===========================================
# stumpwm-contrib modules
# ===========================================
echo "==> Setting up .stumpwm.d"
mkdir -p ~/.stumpwm.d

if [ ! -d ~/.stumpwm.d/stumpwm-contrib ]; then
  echo "==> Cloning stumpwm-contrib"
  git clone https://github.com/stumpwm/stumpwm-contrib.git ~/.stumpwm.d/stumpwm-contrib
else
  echo "    stumpwm-contrib already cloned"
  cd ~/.stumpwm.d/stumpwm-contrib && git pull && cd -
fi

# ===========================================
# Copy config
# ===========================================
echo "==> Copying .stumpwmrc"
if [ -f ~/void-setup/.stumpwmrc ]; then
  cp ~/void-setup/.stumpwmrc ~/.stumpwmrc
  echo "    Copied .stumpwmrc to ~/"
else
  echo "    WARN: ~/void-setup/.stumpwmrc not found, skipping"
fi

# Create Pictures dir for screenshots
mkdir -p ~/Pictures

echo ""
echo "StumpWM setup complete!"
echo "  Binary: $(which stumpwm 2>/dev/null || echo '/usr/local/bin/stumpwm')"
echo "  Config: ~/.stumpwmrc"
echo "  Modules: ~/.stumpwm.d/stumpwm-contrib/"
echo ""
echo "To connect from Emacs: M-x sly-connect RET localhost RET 4005"
echo ""
