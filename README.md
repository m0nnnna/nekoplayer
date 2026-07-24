# NekoPlayer 🐾

A retro 2000s neko-themed music player built with Flutter — think Winamp-era skins, chunky UI, and a mascot that reacts to your music.

## Features

- Local music library playback (`just_audio`, with native Windows/Linux backends)
- CSS-based skin system for retro theming
- Animated neko mascot and retro-styled visualizer, progress bar, and controls
- Playlist/library management with persistent settings

## Getting Started

This is a standard Flutter project.

```bash
flutter pub get
flutter run
```

### Supported platforms

Currently targets Windows and Android (see `windows/` and `android/`), with audio playback via `just_audio` / `just_audio_windows` / `just_audio_media_kit`.

## Project structure

```
lib/
  core/theme/      # Skin/CSS parsing
  models/          # Data models (tracks, skins)
  providers/       # Riverpod state management
  ui/screens/      # App screens
  ui/widgets/      # Retro-themed and neko UI components
assets/
  animations/      # Lottie animations
  images/          # Static art
  skins/           # CSS-based retro skins
```
