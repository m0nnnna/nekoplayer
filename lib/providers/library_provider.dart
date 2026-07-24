import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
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
    final newTracks = result.files
        .where((f) => f.path != null)
        .map((f) => _fileToTrack(f.path!))
        .toList();
    state = [...state, ...newTracks];
  }

  Future<void> _scanDirectory(String dirPath) async {
    final dir = Directory(dirPath);
    final found = <Track>[];
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        final ext = '.${entity.path.split('.').last.toLowerCase()}';
        if (_audioExts.contains(ext)) {
          found.add(_fileToTrack(entity.path));
        }
      }
    }
    state = [...state, ...found];
  }

  Track _fileToTrack(String path) {
    final sep = Platform.pathSeparator;
    final filename = path.split(sep).last;
    final title = filename.replaceAll(RegExp(r'\.[^.]+$'), '');
    return Track(
      id: path,
      title: title,
      artist: 'Unknown Artist',
      album: 'Unknown Album',
      path: path,
    );
  }

  void removeTrack(String id) {
    state = state.where((t) => t.id != id).toList();
  }

  void clear() => state = [];
}

final libraryProvider = NotifierProvider<LibraryNotifier, List<Track>>(LibraryNotifier.new);
