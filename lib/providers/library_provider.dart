import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/track.dart';

const audioExts = {'.mp3', '.flac', '.wav', '.aac', '.m4a', '.ogg', '.opus'};

bool isAudioPath(String path) {
  final dot = path.lastIndexOf('.');
  return dot >= 0 && audioExts.contains(path.substring(dot).toLowerCase());
}

/// The music folder from xdg-user-dirs (~/.config/user-dirs.dirs), else ~/Music.
String? defaultMusicDir() {
  final home = Platform.environment['HOME'];
  if (home == null) return null;
  try {
    final cfg = Platform.environment['XDG_CONFIG_HOME'] ?? '$home/.config';
    for (final line in File('$cfg/user-dirs.dirs').readAsLinesSync()) {
      final m = RegExp(r'^XDG_MUSIC_DIR="(.*)"').firstMatch(line.trim());
      if (m != null) {
        final dir = m.group(1)!.replaceFirst(r'$HOME', home);
        if (dir != home && Directory(dir).existsSync()) return dir;
      }
    }
  } catch (_) {}
  final music = '$home/Music';
  return Directory(music).existsSync() ? music : null;
}

/// Audio files under [dirPath] (recursive, sorted by path).
Future<List<String>> audioFilesUnder(String dirPath) async {
  final paths = <String>[];
  try {
    await for (final entity in Directory(dirPath).list(recursive: true, followLinks: false)) {
      if (entity is File && isAudioPath(entity.path)) paths.add(entity.path);
    }
  } catch (_) {
    // unreadable folder: skip it
  }
  paths.sort();
  return paths;
}

Future<Track> trackFromPath(String path) async {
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

/// Tracks for files and folders opened from outside (file manager, command line).
Future<List<Track>> tracksForPaths(List<String> paths) async {
  final files = <String>[];
  for (final p in paths) {
    if (FileSystemEntity.isDirectorySync(p)) {
      files.addAll(await audioFilesUnder(p));
    } else if (File(p).existsSync()) {
      files.add(p);
    }
  }
  return Future.wait(files.map(trackFromPath));
}

/// The library: folders (scanned again at every start) and single files you
/// added, saved in the app's preferences. On the first run it starts with your
/// Music folder.
class LibraryNotifier extends Notifier<List<Track>> {
  static const _foldersKey = 'library_folders';
  static const _filesKey = 'library_files';
  static const _hiddenKey = 'library_hidden';
  static const _initKey = 'library_initialized';

  List<String> _folders = [];
  List<String> _files = [];
  Set<String> _hidden = {};
  bool scanning = false;

  List<String> get folders => List.unmodifiable(_folders);

  @override
  List<Track> build() {
    _restore();
    return [];
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    _folders = prefs.getStringList(_foldersKey) ?? [];
    _files = prefs.getStringList(_filesKey) ?? [];
    _hidden = (prefs.getStringList(_hiddenKey) ?? []).toSet();
    if (!(prefs.getBool(_initKey) ?? false)) {
      final music = defaultMusicDir();
      if (music != null && !_folders.contains(music)) _folders.add(music);
      await prefs.setBool(_initKey, true);
      await _save();
    }
    await rescan();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_foldersKey, _folders);
    await prefs.setStringList(_filesKey, _files);
    await prefs.setStringList(_hiddenKey, _hidden.toList());
  }

  Future<void> rescan() async {
    scanning = true;
    state = [...state]; // let listeners see `scanning`
    final paths = <String>{};
    for (final f in _folders) {
      paths.addAll(await audioFilesUnder(f));
    }
    paths.addAll(_files.where((f) => File(f).existsSync()));
    paths.removeAll(_hidden);
    final known = {for (final t in state) t.path: t};
    final sorted = paths.toList()..sort();
    final tracks = await Future.wait(sorted.map((p) async => known[p] ?? await trackFromPath(p)));
    scanning = false;
    state = tracks;
  }

  Future<void> addFolder(String dir) async {
    if (_folders.contains(dir)) return;
    _folders = [..._folders, dir];
    await _save();
    await rescan();
  }

  Future<void> removeFolder(String dir) async {
    _folders = _folders.where((f) => f != dir).toList();
    _hidden.removeWhere((h) => h.startsWith('$dir/'));
    await _save();
    await rescan();
  }

  Future<void> pickAndAddFolder() async {
    final result = await FilePicker.getDirectoryPath();
    if (result == null) return;
    await addFolder(result);
  }

  Future<void> pickAndAddFiles() async {
    final result = await FilePicker.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: audioExts.map((e) => e.substring(1)).toList(),
    );
    if (result == null) return;
    final picked = result.files.map((f) => f.path).whereType<String>().toList();
    _files = {..._files, ...picked}.toList();
    _hidden.removeAll(picked);
    await _save();
    await rescan();
  }

  void removeTrack(String id) {
    state = state.where((t) => t.id != id).toList();
    if (_files.contains(id)) {
      _files = _files.where((f) => f != id).toList();
    } else {
      _hidden.add(id);
    }
    _save();
  }

  void clear() => state = [];
}

final libraryProvider = NotifierProvider<LibraryNotifier, List<Track>>(LibraryNotifier.new);
