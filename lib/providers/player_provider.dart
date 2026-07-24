import 'dart:math';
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
  // Queue/index/loop/shuffle are tracked here rather than handed to
  // just_audio's own ConcatenatingAudioSource: just_audio_media_kit's Linux
  // backend throws ("ConcatenatingAudioSourceMessage is currently not
  // supported") on a message-class mismatch against just_audio 0.10.x's
  // ConcatenatingAudioSourceMessage, so the player only ever holds one track
  // at a time and next/previous/loop/shuffle are resolved against our own
  // state.queue instead of just_audio's playlist APIs.
  late final AudioPlayer _player;
  final _random = Random();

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
    _player.processingStateStream.listen((s) {
      if (s == ProcessingState.completed) _onTrackFinished();
    });
    ref.onDispose(_player.dispose);
    return const PlayerState();
  }

  Future<void> playTrack(Track track) async {
    await playQueue([track], 0);
  }

  Future<void> playQueue(List<Track> tracks, int index) async {
    state = state.copyWith(queue: tracks, queueIndex: index, currentTrack: tracks[index]);
    await _player.setAudioSource(AudioSource.uri(Uri.file(tracks[index].path)));
    await _player.play();
  }

  Future<void> _playAtIndex(int index) async {
    state = state.copyWith(queueIndex: index, currentTrack: state.queue[index]);
    await _player.setAudioSource(AudioSource.uri(Uri.file(state.queue[index].path)));
    await _player.play();
  }

  void _onTrackFinished() {
    if (state.loopMode == LoopMode.one) {
      _player.seek(Duration.zero);
      _player.play();
      return;
    }
    if (state.queue.isEmpty) return;
    final atEnd = state.queueIndex >= state.queue.length - 1;
    if (atEnd && state.loopMode == LoopMode.off && !state.shuffled) return;
    next();
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> next() async {
    if (state.queue.isEmpty) return;
    if (state.shuffled) {
      await _playAtIndex(_random.nextInt(state.queue.length));
      return;
    }
    final atEnd = state.queueIndex >= state.queue.length - 1;
    if (atEnd && state.loopMode == LoopMode.off) return;
    await _playAtIndex((state.queueIndex + 1) % state.queue.length);
  }

  Future<void> previous() async {
    if (state.queue.isEmpty) return;
    if (state.shuffled) {
      await _playAtIndex(_random.nextInt(state.queue.length));
      return;
    }
    final atStart = state.queueIndex == 0;
    if (atStart && state.loopMode == LoopMode.off) return;
    await _playAtIndex((state.queueIndex - 1 + state.queue.length) % state.queue.length);
  }

  Future<void> seek(double progress) async {
    final ms = (state.duration.inMilliseconds * progress).round();
    await _player.seek(Duration(milliseconds: ms));
  }

  Future<void> toggleShuffle() async {
    state = state.copyWith(shuffled: !state.shuffled);
  }

  Future<void> cycleLoop() async {
    final next = switch (state.loopMode) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    };
    state = state.copyWith(loopMode: next);
  }
}

final playerProvider = NotifierProvider<PlayerNotifier, PlayerState>(PlayerNotifier.new);
