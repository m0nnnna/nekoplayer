import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../models/track.dart';

class PlayerState {
  final Track? currentTrack;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final List<Track> queue;
  final int queueIndex;
  final LoopMode loopMode;
  final bool shuffled;

  const PlayerState({
    this.currentTrack,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.queue = const [],
    this.queueIndex = 0,
    this.loopMode = LoopMode.off,
    this.shuffled = false,
  });

  double get progress {
    if (duration.inMilliseconds == 0) return 0;
    return position.inMilliseconds / duration.inMilliseconds;
  }

  PlayerState copyWith({
    Track? currentTrack,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    List<Track>? queue,
    int? queueIndex,
    LoopMode? loopMode,
    bool? shuffled,
  }) {
    return PlayerState(
      currentTrack: currentTrack ?? this.currentTrack,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      queue: queue ?? this.queue,
      queueIndex: queueIndex ?? this.queueIndex,
      loopMode: loopMode ?? this.loopMode,
      shuffled: shuffled ?? this.shuffled,
    );
  }
}

class PlayerNotifier extends Notifier<PlayerState> {
  late final AudioPlayer _player;

  @override
  PlayerState build() {
    _player = AudioPlayer();
    _player.playingStream.listen((playing) {
      state = state.copyWith(isPlaying: playing);
    });
    _player.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });
    _player.durationStream.listen((dur) {
      state = state.copyWith(duration: dur ?? Duration.zero);
    });
    _player.currentIndexStream.listen((idx) {
      if (idx != null && idx < state.queue.length) {
        state = state.copyWith(currentTrack: state.queue[idx], queueIndex: idx);
      }
    });
    ref.onDispose(_player.dispose);
    return const PlayerState();
  }

  Future<void> playTrack(Track track) async {
    await playQueue([track], 0);
  }

  Future<void> playQueue(List<Track> tracks, int index) async {
    state = state.copyWith(queue: tracks, queueIndex: index, currentTrack: tracks[index]);
    final sources = tracks.map((t) => AudioSource.uri(Uri.file(t.path))).toList();
    await _player.setAudioSource(
      ConcatenatingAudioSource(children: sources),
      initialIndex: index,
    );
    await _player.play();
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> next() => _player.seekToNext();
  Future<void> previous() => _player.seekToPrevious();

  Future<void> seek(double progress) async {
    final ms = (state.duration.inMilliseconds * progress).round();
    await _player.seek(Duration(milliseconds: ms));
  }

  Future<void> toggleShuffle() async {
    final newShuffle = !state.shuffled;
    await _player.setShuffleModeEnabled(newShuffle);
    state = state.copyWith(shuffled: newShuffle);
  }

  Future<void> cycleLoop() async {
    final next = switch (state.loopMode) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    };
    await _player.setLoopMode(next);
    state = state.copyWith(loopMode: next);
  }
}

final playerProvider = NotifierProvider<PlayerNotifier, PlayerState>(PlayerNotifier.new);
