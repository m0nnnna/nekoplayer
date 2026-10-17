#!/bin/bash
# Install NekoPlayer for your user, as Ultimit's music player (the rail's AUDIO). No root
# needed once the build packages are there. Ultimit itself ships NekoPlayer in
# /opt/ultimit/nekoplayer (its scripts/build-nekoplayer.sh); this script is for working on
# this repo.
#
#   bash ultimit/install-ultimit.sh
#
# Needs the Flutter SDK (`flutter` on PATH, or FLUTTER=/path/to/flutter/bin/flutter) and
# apt: clang cmake ninja-build pkg-config libgtk-3-dev libmpv-dev liblzma-dev.
# Installs the bundle to ~/.local/share/nekoplayer/app, the `nekoplayer` command in
# ~/.local/bin, the menu entry (it opens audio files) and the icon, and makes it the
# player for audio files that have none (or whose player was removed).
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
BIN="${BIN_DIR:-$HOME/.local/bin}"
APP="$DATA_HOME/nekoplayer/app"
FLUTTER="${FLUTTER:-$(command -v flutter || true)}"
[ -x "$FLUTTER" ] || { echo "Flutter SDK not found: put flutter on PATH or set FLUTTER=..." >&2; exit 1; }
MIMES="audio/mpeg;audio/mp3;audio/flac;audio/x-flac;audio/ogg;audio/x-vorbis+ogg;audio/opus;audio/x-opus+ogg;audio/wav;audio/x-wav;audio/vnd.wave;audio/aac;audio/mp4;audio/x-m4a;"

echo "[1/3] Building (flutter build linux --release)"
cd "$REPO"
"$FLUTTER" pub get >/dev/null
"$FLUTTER" build linux --release

echo "[2/3] Installing to $APP"
rm -rf "$APP.new"; mkdir -p "$APP.new" "$BIN"
cp -a build/linux/x64/release/bundle/. "$APP.new/"
rm -rf "$APP"; mv "$APP.new" "$APP"
ln -sfn "$APP/nekoplayer" "$BIN/nekoplayer"

echo "[3/3] Menu entry + icon"
mkdir -p "$DATA_HOME/applications" "$DATA_HOME/icons/hicolor/scalable/apps"
cp "$REPO/ultimit/nekoplayer.svg" "$DATA_HOME/icons/hicolor/scalable/apps/nekoplayer.svg"
cat > "$DATA_HOME/applications/nekoplayer.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=NekoPlayer
GenericName=Music Player
Comment=Play your music
Exec=$APP/nekoplayer %F
Icon=nekoplayer
Terminal=false
Categories=AudioVideo;Audio;Player;
MimeType=$MIMES
StartupWMClass=nekoplayer
StartupNotify=false
EOF
command -v update-desktop-database >/dev/null && update-desktop-database "$DATA_HOME/applications" 2>/dev/null || true
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q -t "$DATA_HOME/icons/hicolor" 2>/dev/null || true

# Audio files open in NekoPlayer unless you picked another player that is still installed.
if command -v xdg-mime >/dev/null; then
    set_types=""
    for t in $(echo "$MIMES" | tr ';' ' '); do
        cur=$(xdg-mime query default "$t" 2>/dev/null || true) keep=""
        for d in "$DATA_HOME" $(echo "${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" | tr : ' '); do
            [ -n "$cur" ] && [ "$cur" != nekoplayer.desktop ] && [ -e "$d/applications/$cur" ] && keep=1
        done
        [ -n "$keep" ] || set_types="$set_types $t"
    done
    [ -z "$set_types" ] || xdg-mime default nekoplayer.desktop $set_types
fi
echo
echo "NekoPlayer installed: $BIN/nekoplayer (make sure $BIN is on PATH)"
