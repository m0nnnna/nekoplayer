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

  String _fmtDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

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
            _ArtworkThumb(track: track, skin: skin),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(track.title, style: TextStyle(color: skin.textPrimary, fontFamily: skin.fontFamily, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('${track.artist} · ${track.album}', style: TextStyle(color: skin.textSecondary, fontFamily: skin.fontFamily, fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (track.durationMs != null) ...[
              Text(_fmtDuration(track.duration), style: TextStyle(color: skin.textSecondary, fontFamily: skin.fontFamily, fontSize: 11)),
              const SizedBox(width: 4),
            ],
            IconButton(icon: Icon(Icons.close, size: 16, color: skin.textSecondary), onPressed: onRemove),
          ],
        ),
      ),
    );
  }
}

class _ArtworkThumb extends StatelessWidget {
  final Track track;
  final skin;
  const _ArtworkThumb({required this.track, required this.skin});

  @override
  Widget build(BuildContext context) {
    final bytes = track.artworkBytes;
    if (bytes == null) {
      return Icon(Icons.music_note, color: skin.accent.withOpacity(0.6), size: 16);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: Image.memory(bytes, width: 28, height: 28, fit: BoxFit.cover),
    );
  }
}
