import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'providers/skin_provider.dart';
import 'ui/screens/player_screen.dart';

void main() {
  if (Platform.isLinux) {
    JustAudioMediaKit.ensureInitialized(linux: true);
  }
  runApp(const ProviderScope(child: NekoPlayerApp()));
}

class NekoPlayerApp extends ConsumerWidget {
  const NekoPlayerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skin = ref.watch(skinProvider);
    return MaterialApp(
      title: 'NekoPlayer',
      debugShowCheckedModeBanner: false,
      theme: skin.toFlutterTheme(),
      home: const PlayerScreen(),
    );
  }
}
