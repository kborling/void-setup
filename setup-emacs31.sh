#!/bin/bash
# Build Emacs 31 from source — run as kevin (NOT root)
# Installs to /usr/local (needs sudo for make install)
set -euo pipefail

EMACS_BRANCH="emacs-31"
BUILD_DIR="$HOME/build/emacs"

echo "==> Cloning Emacs $EMACS_BRANCH branch"
mkdir -p "$HOME/build"
if [ -d "$BUILD_DIR" ]; then
  cd "$BUILD_DIR"
  git fetch origin
  git checkout "$EMACS_BRANCH"
  git pull
else
  git clone --branch "$EMACS_BRANCH" --depth 1 \
    https://git.savannah.gnu.org/git/emacs.git "$BUILD_DIR"
  cd "$BUILD_DIR"
fi

echo "==> Running autogen"
./autogen.sh

echo "==> Configuring (GTK3, native-comp, tree-sitter, sqlite)"
./configure \
  --with-native-compilation=aot \
  --with-tree-sitter \
  --with-json \
  --with-modules \
  --with-gnutls \
  --with-jpeg \
  --with-png \
  --with-rsvg \
  --with-tiff \
  --with-webp \
  --with-gif \
  --with-xpm \
  --with-harfbuzz \
  --with-cairo \
  --with-x-toolkit=gtk3 \
  --with-sqlite3 \
  --with-sound=alsa \
  --with-file-notification=inotify \
  --prefix=/usr/local

echo "==> Building (this will take a while)"
make -j$(nproc)

echo "==> Installing (needs sudo)"
sudo make install

echo ""
echo "Emacs 31 installed to /usr/local/bin/emacs"
emacs --version | head -1
echo ""
