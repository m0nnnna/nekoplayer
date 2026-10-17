# NekoPlayer on Ultimit (branch `ultimit`)

NekoPlayer is Ultimit's music player: the rail's AUDIO button runs `nekoplayer`, and audio
files opened from DATA (or any app) play in it. Ultimit builds it into
`/opt/ultimit/nekoplayer` at a pinned commit of this branch (`scripts/build-nekoplayer.sh` in
the Ultimit repo), so releases and edge updates carry it. For working on this repo:
`bash ultimit/install-ultimit.sh` (per user, see the script).

## Ultimit look

`lib/core/ultimit/ultimit_theme.dart` mirrors the skins in Ultimit's `shell/Theme.qml` (mine,
amber, silver, verdant) and the custom accent rules (`_accented()`), read from
`~/.config/ultimit/shell.json` and checked every 2 s, so changing the skin or accent in
Ultimit's Settings re-skins the player while it runs. `lib/ui/ultimit/` is the desktop layout:
a library table with search, a now-playing panel (cover, level bars, up next), a transport bar
(prev/play/next, seek, shuffle, repeat, volume) and settings (library folders, look, keys).
`u_widgets.dart` has the pieces: chamfered boxes and buttons, thin-line icons drawn in code,
Share Tech Mono labels, Michroma headings, Chakra Petch text (Ultimit installs the fonts),
corner brackets. The neko stays as two ears on the wordmark and a line-art cat for empty
states and tracks without cover art.

Which look: Settings > Look (`auto` = Ultimit on an Ultimit desktop, neko classic elsewhere).
`NEKOPLAYER_THEME=neko|ultimit` overrides it for testing; `ULTIMIT_SKIN` picks a skin as it
does for the shell. The classic look, CSS skins and mascot are unchanged.

## Library

Saved in the app's preferences (`~/.local/share/io.github.m0nnnna.nekoplayer/`): folders
(scanned again at every start), single files, and tracks you removed. The first run adds the
xdg-user-dirs Music folder. Files opened from outside play as their own queue without being
added to the library.

## Linux runner

`linux/runner/my_application.cc`: one NekoPlayer per user (`G_APPLICATION_HANDLES_OPEN`,
application id `io.github.m0nnnna.nekoplayer`). `nekoplayer FILE...` in a second process
forwards the files to the first over D-Bus and exits; the first sends them to Dart on the
`nekoplayer/open` method channel (`lib/core/platform/open_files.dart`). Files that arrive
before Dart listens wait in the runner until Dart calls `ready`. The prgname, and so the
Wayland app_id, is `nekoplayer` (Ultimit's rail matches it). No GTK header bar except on
GNOME: Ultimit draws the titlebar.

## Playback fix

just_audio's `play()` is a no-op while it believes it is playing, and the media_kit (mpv)
backend pauses when a new file loads, so changing tracks mid-song (next, previous, the end of
a track, a click in the library) left it silent. `PlayerNotifier._load()` pauses, loads, then
plays. Volume is saved.

## Desktop entry

`nekoplayer.desktop`: `Exec=... %F`, `MimeType=` the audio types (mp3, flac, ogg/vorbis,
opus, wav, aac, m4a), `Icon=nekoplayer` (`ultimit/nekoplayer.svg`), `StartupWMClass=nekoplayer`.

Not done yet: MPRIS (media keys outside the window, Ultimit's media controls), a real
spectrum analyser (the bars animate, as the classic visualizer does).
