# NekoPlayer on nekOS

nekOS is a custom desktop environment (Void Linux, running nested inside WSL2 via
Xephyr) — see [nekOS](https://github.com/m0nnnna/nekos). This folder documents and
installs the Linux desktop build of NekoPlayer for it.

## Install

```bash
git clone https://github.com/m0nnnna/nekoplayer.git
cd nekoplayer
sudo sh nekos/install-nekos.sh
```

This installs build dependencies, clones a native Linux Flutter SDK to `/opt/flutter`
(the same Flutter SDK used for Windows/Android builds won't run under Void's shell --
its scripts have CRLF line endings), builds the release bundle, installs it to
`/opt/nekoplayer`, and writes a `.desktop` entry.

## Why the `linux/` platform folder exists

`android/` and `windows/` were already in this repo; `linux/` (generated via
`flutter create --platforms=linux .`) was added as part of the nekOS port so
`flutter build linux` works. It's standard Flutter platform scaffolding, not
nekOS-specific, and lives at the repo root like the other platform folders.

## Linux audio backend

`just_audio` has no native Linux implementation, so `pubspec.yaml` adds
[`just_audio_media_kit`](https://pub.dev/packages/just_audio_media_kit) (backed by
libmpv via `media_kit`) as the Linux audio engine, initialized in `main.dart`:

```dart
if (Platform.isLinux) {
  JustAudioMediaKit.ensureInitialized(linux: true);
}
```

**Known compatibility bug worked around here:** `just_audio_media_kit` 2.1.0's Linux
backend throws `Unsupported operation: ConcatenatingAudioSourceMessage is currently not
supported` when handed a `ConcatenatingAudioSource` built by `just_audio` 0.10.6 -- the
plugin's own `is ConcatenatingAudioSourceMessage` type check doesn't match, likely
message-class skew between `just_audio_platform_interface` versions. Rather than pin to
older package versions, `lib/providers/player_provider.dart` manages the play
queue/shuffle/loop state itself (it already tracked `queue`/`queueIndex` in Riverpod
state) instead of depending on just_audio's playlist API -- this works identically
across all platforms, not just Linux, so there's no platform branch in that file.

## File picker needs a running portal

`file_picker`'s Linux backend only talks to `org.freedesktop.portal.Desktop` over
D-Bus (no native GTK fallback) -- "Add files"/"Add folder" will hang forever without
a running portal implementing `FileChooser`. `install-nekos.sh` installs
`xdg-desktop-portal` + `xdg-desktop-portal-gtk` and forces the gtk backend via
`/etc/xdg-desktop-portal/portals.conf` (its own `.portal` file only self-registers
under `UseIn=gnome`, and nekOS's WM isn't GNOME), but **the daemons still need to be
running in your session** -- installing the packages alone isn't enough.

nekOS's own repo (`provision/start-session.sh`) starts both daemons automatically on
every session launch, sharing the session's D-Bus bus. If you're running NekoPlayer
outside of a full nekOS session, start them yourself against your session bus:

```bash
/usr/libexec/xdg-desktop-portal-gtk &
sleep 1
/usr/libexec/xdg-desktop-portal &
```

## How nekOS wires this in

nekOS's own repo (`provision/install-nekoplayer.sh`) looks for
`/opt/nekoplayer/nekoplayer` and, if present, writes the `.desktop` entry (this repo's
installer does the same, plus the actual build). The expected flow there:

1. From the Windows host: sync this repo into the nekOS WSL distro
   (`robocopy N:\projects\nekoplayer \\wsl.localhost\nekos-void\root\nekoplayer /E /XD .dart_tool build .idea .git android`).
2. Build inside the distro: `cd /root/nekoplayer && flutter pub get && flutter build linux --release`,
   then `cp -a build/linux/x64/release/bundle/. /opt/nekoplayer/`.
3. nekOS's `start-session.sh` runs `install-nekoplayer.sh` on every session start,
   which picks up the built bundle and (re)writes the `.desktop` entry.

`nekos/install-nekos.sh` in this repo is the standalone equivalent -- it does the
whole build + install in one step for anyone running NekoPlayer on Void Linux
directly (nekOS or otherwise), without needing the nekOS repo at all.
