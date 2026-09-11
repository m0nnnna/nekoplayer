import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/neko_skin.dart';
import '../../providers/mascot_provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/skin_provider.dart';
import '../widgets/neko/neko_mascot.dart';
import '../widgets/player/player_controls.dart';
import '../widgets/retro/retro_visualizer.dart';
import 'library_screen.dart';
import 'settings_screen.dart';

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skin = ref.watch(skinProvider);
    final player = ref.watch(playerProvider);
    final mascot = ref.watch(mascotProvider);

    final nekoState = player.isPlaying
        ? NekoState.dancing
        : player.currentTrack == null
            ? NekoState.sleeping
            : NekoState.idle;

    return Scaffold(
      backgroundColor: skin.background,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(skin: skin),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (mascot.enabled) ...[
                    NekoMascot(nekoState: nekoState, size: mascot.size),
                    const SizedBox(height: 12),
                  ],
                  // Visualizer
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: SizedBox(
                      height: 64,
                      child: RetroVisualizer(isPlaying: player.isPlaying, skin: skin),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PlayerControls(skin: skin),
                ],
              ),
            ),
            _BottomNav(skin: skin),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final NekoSkin skin;
  const _TopBar({required this.skin});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: skin.surface,
        border: Border(bottom: BorderSide(color: skin.accent.withOpacity(0.4), width: 1)),
      ),
      child: Row(
        children: [
          Text('★ NekoPlayer ★', style: TextStyle(color: skin.accent, fontFamily: skin.fontFamily, fontSize: 18, letterSpacing: 2)),
          const Spacer(),
          Icon(Icons.circle, size: 8, color: skin.accent),
          const SizedBox(width: 4),
          Icon(Icons.circle, size: 8, color: skin.accent.withOpacity(0.5)),
          const SizedBox(width: 4),
          Icon(Icons.circle, size: 8, color: skin.accent.withOpacity(0.2)),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final NekoSkin skin;
  const _BottomNav({required this.skin});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: skin.surface,
        border: Border(top: BorderSide(color: skin.accent.withOpacity(0.4), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(icon: Icons.music_note, label: 'PLAYER', skin: skin, selected: true, onTap: () {}),
          _NavItem(
            icon: Icons.library_music,
            label: 'LIBRARY',
            skin: skin,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen())),
          ),
          _NavItem(
            icon: Icons.tune,
            label: 'SKINS',
            skin: skin,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final NekoSkin skin;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.skin,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? skin.accent : skin.textSecondary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            Text(label, style: TextStyle(color: color, fontFamily: skin.fontFamily, fontSize: 9, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}
