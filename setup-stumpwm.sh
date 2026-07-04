#!/bin/bash
# StumpWM user setup — run as kevin (NOT root)
# Installs Quicklisp, stumpwm-contrib, and sets up .stumpwm.d
set -euo pipefail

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

echo "==> Installing Common Lisp dependencies"
sbcl --non-interactive \
  --load ~/quicklisp/setup.lisp \
  --eval '(ql:quickload (list "clx-truetype" "slynk" "zpng" "xembed"))' \
  --eval '(quit)'

echo "==> Setting up .stumpwm.d"
mkdir -p ~/.stumpwm.d

if [ ! -d ~/.stumpwm.d/stumpwm-contrib ]; then
  echo "==> Cloning stumpwm-contrib"
  git clone https://github.com/stumpwm/stumpwm-contrib.git ~/.stumpwm.d/stumpwm-contrib
else
  echo "    stumpwm-contrib already cloned"
  cd ~/.stumpwm.d/stumpwm-contrib && git pull && cd -
fi

echo "==> Copying .stumpwmrc"
if [ -f ~/void-setup/.stumpwmrc ]; then
  cp ~/void-setup/.stumpwmrc ~/.stumpwmrc
  echo "    Copied .stumpwmrc to ~/"
else
  echo "    WARN: ~/void-setup/.stumpwmrc not found, skipping"
fi

echo ""
echo "StumpWM setup complete!"
echo "  Config:  ~/.stumpwmrc"
echo "  Modules: ~/.stumpwm.d/stumpwm-contrib/"
echo ""
echo "To connect from Emacs: M-x sly-connect RET localhost RET 4005"
echo ""
