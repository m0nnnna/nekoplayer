import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/skin_provider.dart';
import '../../models/track.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skin = ref.watch(skinProvider);
    final tracks = ref.watch(libraryProvider);
    final libraryNotifier = ref.read(libraryProvider.notifier);
    final playerNotifier = ref.read(playerProvider.notifier);

    return Scaffold(
      backgroundColor: skin.background,
      appBar: AppBar(
        backgroundColor: skin.surface,
        title: Text('★ LIBRARY ★', style: TextStyle(color: skin.accent, fontFamily: skin.fontFamily, letterSpacing: 2, fontSize: 16)),
        iconTheme: IconThemeData(color: skin.accent),
        actions: [
          IconButton(
            icon: Icon(Icons.create_new_folder_outlined, color: skin.accent),
            tooltip: 'Add folder',
            onPressed: libraryNotifier.pickAndAddFolder,
          ),
          IconButton(
            icon: Icon(Icons.audio_file_outlined, color: skin.accent),
            tooltip: 'Add files',
            onPressed: libraryNotifier.pickAndAddFiles,
          ),
        ],
      ),
      body: tracks.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('( >ω< )', style: TextStyle(color: skin.accent, fontFamily: skin.fontFamily, fontSize: 32)),
                  const SizedBox(height: 12),
                  Text('No tracks yet!', style: TextStyle(color: skin.textSecondary, fontFamily: skin.fontFamily, fontSize: 14)),
                  Text('Add a folder or files above', style: TextStyle(color: skin.textSecondary, fontFamily: skin.fontFamily, fontSize: 11)),
                ],
              ),
            )
          : ListView.builder(
              itemCount: tracks.length,
              itemBuilder: (context, i) {
                final track = tracks[i];
                return _TrackTile(
                  track: track,
                  skin: skin,
                  onTap: () => playerNotifier.playQueue(tracks, i),
                  onRemove: () => libraryNotifier.removeTrack(track.id),
                );
              },
            ),
    );
  }
}

class _TrackTile extends StatelessWidget {
  final Track track;
  final skin;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _TrackTile({required this.track, required this.skin, required this.onTap, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: skin.accent.withOpacity(0.1), width: 1)),
        ),
        child: Row(
          children: [
            Icon(Icons.music_note, color: skin.accent.withOpacity(0.6), size: 16),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(track.title, style: TextStyle(color: skin.textPrimary, fontFamily: skin.fontFamily, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(track.artist, style: TextStyle(color: skin.textSecondary, fontFamily: skin.fontFamily, fontSize: 10)),
                ],
              ),
            ),
            IconButton(icon: Icon(Icons.close, size: 16, color: skin.textSecondary), onPressed: onRemove),
          ],
        ),
      ),
    );
  }
}
