import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'core/platform/open_files.dart';
import 'core/ultimit/ultimit_theme.dart';
import 'providers/library_provider.dart';
import 'providers/look_provider.dart';
import 'providers/player_provider.dart';
import 'providers/skin_provider.dart';
import 'ui/screens/player_screen.dart';
import 'ui/ultimit/ultimit_player.dart';

void main() {
  if (Platform.isLinux) {
    JustAudioMediaKit.ensureInitialized(linux: true);
  }
  runApp(const ProviderScope(child: NekoPlayerApp()));
}

class NekoPlayerApp extends ConsumerStatefulWidget {
  const NekoPlayerApp({super.key});

  @override
  ConsumerState<NekoPlayerApp> createState() => _NekoPlayerAppState();
}

class _NekoPlayerAppState extends ConsumerState<NekoPlayerApp> {
  @override
  void initState() {
    super.initState();
    // Files opened from the desktop (DATA, `nekoplayer FILE...`) play at once,
    // as their own queue, without being added to the library.
    OpenFiles.listen((paths) async {
      final tracks = await tracksForPaths(paths);
      if (tracks.isNotEmpty) await ref.read(playerProvider.notifier).playQueue(tracks, 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(useUltimitLookProvider)) {
      final p = ref.watch(ultimitSkinProvider);
      return MaterialApp(
        title: 'NekoPlayer',
        debugShowCheckedModeBanner: false,
        theme: ultimitThemeData(p),
        home: const UltimitPlayer(),
      );
    }
    final skin = ref.watch(skinProvider);
    return MaterialApp(
      title: 'NekoPlayer',
      debugShowCheckedModeBanner: false,
      theme: skin.toFlutterTheme(),
      home: const PlayerScreen(),
    );
  }
}
