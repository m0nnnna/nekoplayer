import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import '../models/track.dart';

class LibraryNotifier extends Notifier<List<Track>> {
  static const _audioExts = {'.mp3', '.flac', '.wav', '.aac', '.m4a', '.ogg', '.opus'};

  @override
  List<Track> build() => [];

  Future<void> pickAndAddFolder() async {
    final result = await FilePicker.getDirectoryPath();
    if (result == null) return;
    await _scanDirectory(result);
  }

  Future<void> pickAndAddFiles() async {
    final result = await FilePicker.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['mp3', 'flac', 'wav', 'aac', 'm4a', 'ogg', 'opus'],
    );
    if (result == null) return;
    final newTracks = await Future.wait(
      result.files.where((f) => f.path != null).map((f) => _fileToTrack(f.path!)),
    );
    state = [...state, ...newTracks];
  }

  Future<void> _scanDirectory(String dirPath) async {
    final dir = Directory(dirPath);
    final paths = <String>[];
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        final ext = '.${entity.path.split('.').last.toLowerCase()}';
        if (_audioExts.contains(ext)) paths.add(entity.path);
      }
    }
    final found = await Future.wait(paths.map(_fileToTrack));
    state = [...state, ...found];
  }

  Future<Track> _fileToTrack(String path) async {
    final sep = Platform.pathSeparator;
    final filename = path.split(sep).last;
    final fallbackTitle = filename.replaceAll(RegExp(r'\.[^.]+$'), '');

    try {
      final metadata = readMetadata(File(path), getImage: true);
      return Track(
        id: path,
        title: (metadata.title?.isNotEmpty ?? false) ? metadata.title! : fallbackTitle,
        artist: (metadata.artist?.isNotEmpty ?? false) ? metadata.artist! : 'Unknown Artist',
        album: (metadata.album?.isNotEmpty ?? false) ? metadata.album! : 'Unknown Album',
        path: path,
        durationMs: metadata.duration?.inMilliseconds,
        artworkBytes: metadata.pictures.isNotEmpty ? metadata.pictures.first.bytes : null,
      );
    } catch (_) {
      // Untagged or corrupt file -- fall back to filename-derived info.
      return Track(
        id: path,
        title: fallbackTitle,
        artist: 'Unknown Artist',
        album: 'Unknown Album',
        path: path,
      );
    }
  }

  void removeTrack(String id) {
    state = state.where((t) => t.id != id).toList();
  }

  void clear() => state = [];
}

final libraryProvider = NotifierProvider<LibraryNotifier, List<Track>>(LibraryNotifier.new);
