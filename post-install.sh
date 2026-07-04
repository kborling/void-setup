#!/bin/bash
# Void Linux Post-Install Script
# For: HP laptop, Intel 11th Gen i9-11950H + NVIDIA RTX A2000 Mobile
# WM: StumpWM | Audio: PipeWire | Shell: bash/zsh
set -euo pipefail

echo "==> Updating system"
xbps-install -Syu

echo "==> Enabling non-free repo"
xbps-install -Sy void-repo-nonfree

echo "==> Installing core system packages"
xbps-install -Sy \
  linux-firmware \
  intel-ucode \
  sof-firmware \
  dbus \
  elogind \
  seatd \
  polkit

# --- Xorg ---
echo "==> Installing Xorg"
xbps-install -Sy \
  xorg-minimal \
  xinit \
  xauth \
  xset \
  xsetroot \
  xrandr \
  setxkbmap \
  xrdb \
  libinput \
  xf86-input-libinput \
  xf86-video-intel \
  dmenu

# --- StumpWM + Common Lisp ---
# StumpWM is not in Void repos — built via Quicklisp in setup-stumpwm.sh
echo "==> Installing StumpWM build dependencies"
xbps-install -Sy \
  sbcl \
  autoconf \
  automake \
  pkg-config \
  libXft-devel \
  libXinerama-devel \
  libXrandr-devel

# --- Emacs ---
# Void has Emacs 30.2. Emacs 31 is not released yet (branch cut May 2026).
# Build from git for Emacs 31 — see setup-emacs31.sh
echo "==> Installing Emacs build dependencies"
xbps-install -Sy \
  git \
  autoconf \
  automake \
  texinfo \
  pkg-config \
  ncurses-devel \
  gtk+3-devel \
  libXaw-devel \
  libXi-devel \
  dbus-devel \
  acl-devel \
  gnutls-devel \
  libjpeg-turbo-devel \
  tiff-devel \
  giflib-devel \
  libpng-devel \
  libwebp-devel \
  libXpm-devel \
  librsvg-devel \
  harfbuzz-devel \
  cairo-devel \
  gmp-devel \
  sqlite-devel \
  tree-sitter-devel \
  libgccjit-devel \
  jansson-devel

# --- Terminal + Shell ---
echo "==> Installing terminal & shell tools"
xbps-install -Sy \
  kitty \
  st \
  bash \
  zsh \
  tmux

# --- Modern CLI ---
echo "==> Installing modern CLI tools"
xbps-install -Sy \
  ripgrep \
  fd \
  fzf \
  bat \
  eza \
  zoxide \
  delta \
  htop \
  vim \
  git \
  curl \
  wget \
  unzip \
  ncurses

# --- Networking ---
echo "==> Installing network tools"
xbps-install -Sy \
  NetworkManager \
  nm-tray

# --- Audio (PipeWire) ---
echo "==> Installing PipeWire audio stack"
xbps-install -Sy \
  pipewire \
  wireplumber \
  alsa-pipewire \
  libspa-bluetooth \
  pulseaudio-utils \
  pavucontrol

# --- Bluetooth ---
echo "==> Installing Bluetooth"
xbps-install -Sy \
  bluez \
  blueman

# --- Power Management ---
echo "==> Installing power management"
xbps-install -Sy tlp

# --- Browsers ---
echo "==> Installing browsers"
xbps-install -Sy firefox

# --- Desktop Utilities ---
echo "==> Installing desktop utilities"
xbps-install -Sy \
  dunst \
  picom \
  feh \
  redshift \
  maim \
  scrot \
  i3lock \
  brightnessctl \
  xsettingsd \
  pcmanfm-qt \
  ranger \
  xdg-utils \
  xclip \
  xdotool

# --- Fonts ---
echo "==> Installing fonts"
xbps-install -Sy \
  noto-fonts-ttf \
  noto-fonts-emoji \
  font-awesome

# JetBrains Mono is not in Void repos — install manually
echo "==> Installing JetBrains Mono font"
JBMONO_VER="2.304"
mkdir -p /usr/share/fonts/TTF
curl -fsSL "https://github.com/JetBrains/JetBrainsMono/releases/download/v${JBMONO_VER}/JetBrainsMono-${JBMONO_VER}.zip" -o /tmp/jbmono.zip
unzip -o /tmp/jbmono.zip -d /tmp/jbmono
cp /tmp/jbmono/fonts/ttf/*.ttf /usr/share/fonts/TTF/
fc-cache -fv
rm -rf /tmp/jbmono /tmp/jbmono.zip

# --- Dev Tools ---
echo "==> Installing dev tools"
xbps-install -Sy \
  nodejs \
  gcc \
  make \
  cmake \
  python3 \
  github-cli

# --- Media ---
echo "==> Installing media tools"
xbps-install -Sy \
  ffmpeg \
  sox \
  spotifyd

# --- Misc ---
echo "==> Installing misc tools"
xbps-install -Sy \
  aspell \
  aspell-en \
  flatpak \
  openssh

# ===========================================
# SERVICES (runit)
# ===========================================
echo "==> Enabling services"

ln -sf /etc/sv/dbus /var/service/
ln -sf /etc/sv/seatd /var/service/
ln -sf /etc/sv/NetworkManager /var/service/
ln -sf /etc/sv/bluetoothd /var/service/
ln -sf /etc/sv/tlp /var/service/
ln -sf /etc/sv/sshd /var/service/

# ===========================================
# UDEV RULES
# ===========================================
echo "==> Writing udev rules"

# NVIDIA PCIe runtime PM — power down GPU when driver unbound
cat > /etc/udev/rules.d/80-nvidia-pm.rules << 'EOF'
ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", TEST=="power/control", ATTR{power/control}="auto"
EOF

# Backlight permissions for brightnessctl without root
cat > /etc/udev/rules.d/90-backlight.rules << 'EOF'
ACTION=="add", SUBSYSTEM=="backlight", RUN+="/bin/chgrp video /sys/class/backlight/%k/brightness", RUN+="/bin/chmod g+w /sys/class/backlight/%k/brightness"
EOF

# ===========================================
# KERNEL PARAMETERS
# ===========================================
echo "==> Configuring GRUB kernel parameters"

GRUB_FILE="/etc/default/grub"
if grep -q "^GRUB_CMDLINE_LINUX_DEFAULT" "$GRUB_FILE"; then
  sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT="mem_sleep_default=deep acpi_osi=Linux modprobe.blacklist=nouveau nvidia.NVreg_PreserveVideoMemoryAllocations=1 nvidia.NVreg_TemporaryFilePath=\/var\/tmp i915.enable_psr=0 i915.enable_dc=0 i915.enable_psr2_sel_fetch=0"/' "$GRUB_FILE"
else
  echo 'GRUB_CMDLINE_LINUX_DEFAULT="mem_sleep_default=deep acpi_osi=Linux modprobe.blacklist=nouveau nvidia.NVreg_PreserveVideoMemoryAllocations=1 nvidia.NVreg_TemporaryFilePath=/var/tmp i915.enable_psr=0 i915.enable_dc=0 i915.enable_psr2_sel_fetch=0"' >> "$GRUB_FILE"
fi

grub-mkconfig -o /boot/grub/grub.cfg

# ===========================================
# XORG CONFIG
# ===========================================
echo "==> Writing Xorg configs"

mkdir -p /etc/X11/xorg.conf.d

# Keyboard: Dvorak + CapsLock->Ctrl + shift toggle
cat > /etc/X11/xorg.conf.d/00-keyboard.conf << 'EOF'
Section "InputClass"
    Identifier "keyboard"
    MatchIsKeyboard "on"
    Option "XkbLayout" "us,us"
    Option "XkbVariant" "dvorak,"
    Option "XkbOptions" "ctrl:nocaps,grp:shifts_toggle"
EndSection
EOF

# Touchpad
cat > /etc/X11/xorg.conf.d/30-touchpad.conf << 'EOF'
Section "InputClass"
    Identifier "touchpad"
    MatchIsTouchpad "on"
    Driver "libinput"
    Option "Tapping" "on"
    Option "TappingButtonMap" "lrm"
    Option "NaturalScrolling" "true"
    Option "ScrollMethod" "twofinger"
    Option "DisableWhileTyping" "true"
EndSection
EOF

# Intel GPU (modesetting for 11th gen)
cat > /etc/X11/xorg.conf.d/20-intel.conf << 'EOF'
Section "Device"
    Identifier "Intel"
    Driver "modesetting"
    Option "TearFree" "true"
EndSection
EOF

# ===========================================
# SUDOERS
# ===========================================
echo "==> Configuring sudoers"

if ! grep -q "^%wheel" /etc/sudoers; then
  echo "%wheel ALL=(ALL) ALL" >> /etc/sudoers
fi

# ===========================================
# USER XINITRC
# ===========================================
echo "==> Writing user .xinitrc"

KEVIN_HOME="/home/kevin"
cat > "$KEVIN_HOME/.xinitrc" << 'XINITRC'
#!/bin/sh

# Keyboard repeat rate (250ms delay, 30 cps)
xset r rate 250 30

# Hide X cursor when idle
xsetroot -cursor_name left_ptr

# Start PipeWire audio
pipewire &
wireplumber &
pipewire-pulse &

# Notification daemon
dunst &

# Compositor
picom &

# Network tray (runs in stumpwm stumptray)
# nm-tray &

# Bluetooth tray
blueman-applet &

# Redshift (night light)
redshift &

# Spotifyd
spotifyd &

# SSH agent
eval "$(ssh-agent -s)"

# Start StumpWM
exec stumpwm
XINITRC

chown kevin:kevin "$KEVIN_HOME/.xinitrc"
chmod +x "$KEVIN_HOME/.xinitrc"

# ===========================================
# BRAVE BROWSER (via Flatpak)
# ===========================================
echo "==> Installing Brave via Flatpak"
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -y flathub com.brave.Browser

echo ""
echo "============================================"
echo "  Post-install complete!"
echo "============================================"
echo ""
echo "Next steps:"
echo "  1. Run (as kevin): bash ~/void-setup/setup-emacs31.sh"
echo "  2. Run (as kevin): bash ~/void-setup/setup-stumpwm.sh"
echo "  3. Reboot"
echo "  4. Login as kevin, run: startx"
echo "  5. Install Nix: sh <(curl -L https://nixos.org/nix/install) --daemon"
echo "  6. Copy your dotfiles (~/.emacs.d, ~/.config/kitty, ~/.config/dunst, etc.)"
echo ""
echo "Runit cheatsheet:"
echo "  sv status /var/service/*       # all services status"
echo "  sv restart NetworkManager      # restart a service"
echo "  ln -s /etc/sv/foo /var/service/ # enable a service"
echo "  rm /var/service/foo             # disable a service"
echo ""
