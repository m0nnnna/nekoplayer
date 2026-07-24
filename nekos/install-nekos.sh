#!/bin/sh
# NekoPlayer build + install script for nekOS (Void Linux).
# Run as root inside the nekOS/Void Linux environment: sh nekos/install-nekos.sh
#
# Builds the Flutter Linux desktop target and installs the release bundle to
# /opt/nekoplayer, then writes a .desktop entry so nekOS's launcher (or any
# XDG-aware app menu) picks it up.
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Error: please run as root (sudo sh nekos/install-nekos.sh)"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
INSTALL_DIR="/opt/nekoplayer"

echo "[1/4] Installing system dependencies..."
xbps-install -Sy \
    gtk+3-devel \
    mpv \
    mpv-devel \
    clang \
    cmake \
    ninja \
    pkg-config \
    curl \
    git \
    unzip \
    xdg-desktop-portal \
    xdg-desktop-portal-gtk

# file_picker's Linux backend (used by NekoPlayer's "Add files"/"Add folder")
# talks to the freedesktop portal over D-Bus with no native fallback -- if
# nothing implements org.freedesktop.impl.portal.FileChooser, those calls
# hang forever. Only xdg-desktop-portal-gtk is installed above, and its own
# .portal file only self-registers under UseIn=gnome, so force it as the
# default backend regardless of $XDG_CURRENT_DESKTOP. Also make sure both
# portal daemons are actually running in your session (see the note at the
# bottom of this script) -- installing the packages alone isn't enough.
mkdir -p /etc/xdg-desktop-portal
if [ ! -f /etc/xdg-desktop-portal/portals.conf ]; then
    cat > /etc/xdg-desktop-portal/portals.conf <<'EOF'
[preferred]
default=gtk
EOF
fi

echo
echo "[2/4] Setting up a native Linux Flutter SDK..."
# The Flutter SDK you may already have for Windows/Android development has
# CRLF line endings in its shell scripts and will not run under Void's /bin/sh
# or bash. Clone a dedicated Linux SDK instead.
if [ ! -d /opt/flutter ]; then
    git clone --depth 1 -b stable https://github.com/flutter/flutter.git /opt/flutter
fi
git config --global --add safe.directory /opt/flutter
export PATH="/opt/flutter/bin:$PATH"
flutter config --enable-linux-desktop >/dev/null 2>&1 || true

echo
echo "[3/4] Building the Linux release bundle..."
git config --global --add safe.directory "$REPO_DIR"
cd "$REPO_DIR"
flutter pub get
flutter build linux --release

echo
echo "[4/4] Installing to $INSTALL_DIR and writing the .desktop entry..."
mkdir -p "$INSTALL_DIR"
cp -a build/linux/x64/release/bundle/. "$INSTALL_DIR/"

APPS="${HOME}/.local/share/applications"
mkdir -p "$APPS"
cat > "$APPS/nekoplayer.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=NekoPlayer
Comment=Retro neko-themed music player
Icon=multimedia-audio-player
Exec=$INSTALL_DIR/nekoplayer
Terminal=false
Categories=AudioVideo;Audio;Player;
EOF

echo
echo "========================================"
echo "Installation Complete!"
echo "========================================"
echo
echo "Install location: $INSTALL_DIR"
echo "Launch directly:  $INSTALL_DIR/nekoplayer"
echo
echo "NOTE: your session needs a running xdg-desktop-portal + xdg-desktop-portal-gtk"
echo "for the file picker to work (see README.md in this folder for how nekOS"
echo "starts them at session launch)."
echo
