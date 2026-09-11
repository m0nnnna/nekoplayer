import 'dart:typed_data';

class Track {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String path;
  final int? durationMs;
  final Uint8List? artworkBytes;

  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.path,
    this.durationMs,
    this.artworkBytes,
  });

  Duration get duration => Duration(milliseconds: durationMs ?? 0);

  Track copyWith({
    String? title,
    String? artist,
    String? album,
    Uint8List? artworkBytes,
  }) {
    return Track(
      id: id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      path: path,
      durationMs: durationMs,
      artworkBytes: artworkBytes ?? this.artworkBytes,
    );
  }
}
