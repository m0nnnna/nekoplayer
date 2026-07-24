import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../../models/neko_skin.dart';
import '../../../providers/player_provider.dart';
import '../retro/retro_button.dart';
import '../retro/retro_progress_bar.dart';

class PlayerControls extends ConsumerWidget {
  final NekoSkin skin;
  const PlayerControls({super.key, required this.skin});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider);
    final notifier = ref.read(playerProvider.notifier);

    String _fmt(Duration d) {
      final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
      final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
      return '$m:$s';
    }

    return Column(
      children: [
        // Track info
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            children: [
              Text(
                player.currentTrack?.title ?? 'NO TRACK',
                style: TextStyle(color: skin.accent, fontSize: 16, fontFamily: skin.fontFamily, letterSpacing: 1),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              Text(
                player.currentTrack?.artist ?? '---',
                style: TextStyle(color: skin.textSecondary, fontSize: 12, fontFamily: skin.fontFamily),
              ),
            ],
          ),
        ),
        // Progress bar + timestamps
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Text(_fmt(player.position), style: TextStyle(color: skin.textSecondary, fontSize: 11, fontFamily: skin.fontFamily)),
              const SizedBox(width: 8),
              Expanded(
                child: RetroProgressBar(
                  progress: player.progress,
                  skin: skin,
                  onSeek: notifier.seek,
                ),
              ),
              const SizedBox(width: 8),
              Text(_fmt(player.duration), style: TextStyle(color: skin.textSecondary, fontSize: 11, fontFamily: skin.fontFamily)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Control buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RetroButton(
              skin: skin,
              size: 36,
              onPressed: notifier.toggleShuffle,
              child: Icon(
                Icons.shuffle,
                size: 16,
                color: player.shuffled ? skin.accent : skin.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            RetroButton(skin: skin, size: 36, onPressed: notifier.previous, child: Icon(Icons.skip_previous, size: 18, color: skin.textPrimary)),
            const SizedBox(width: 8),
            RetroButton(
              skin: skin,
              size: 48,
              onPressed: notifier.togglePlayPause,
              child: Icon(
                player.isPlaying ? Icons.pause : Icons.play_arrow,
                size: 24,
                color: skin.accent,
              ),
            ),
            const SizedBox(width: 8),
            RetroButton(skin: skin, size: 36, onPressed: notifier.next, child: Icon(Icons.skip_next, size: 18, color: skin.textPrimary)),
            const SizedBox(width: 8),
            RetroButton(
              skin: skin,
              size: 36,
              onPressed: notifier.cycleLoop,
              child: Icon(
                player.loopMode == LoopMode.one ? Icons.repeat_one : Icons.repeat,
                size: 16,
                color: player.loopMode != LoopMode.off ? skin.accent : skin.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
