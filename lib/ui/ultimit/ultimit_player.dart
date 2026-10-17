import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../core/ultimit/ultimit_theme.dart';
import '../../models/track.dart';
import '../../providers/library_provider.dart';
import '../../providers/look_provider.dart';
import '../../providers/player_provider.dart';
import 'u_widgets.dart';

String _fmt(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(h > 0 ? 2 : 1, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

ThemeData ultimitThemeData(UltimitPalette p) => ThemeData(
      brightness: p.light ? Brightness.light : Brightness.dark,
      scaffoldBackgroundColor: p.bg1,
      fontFamily: UltimitFonts.ui,
      fontFamilyFallback: UltimitFonts.fallback,
      colorScheme: (p.light ? const ColorScheme.light() : const ColorScheme.dark()).copyWith(
        primary: p.accent,
        onPrimary: p.onAccent,
        surface: p.solid,
        onSurface: p.fg,
        error: p.bad,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.accent.withValues(alpha: .35),
        selectionHandleColor: p.accent,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(p.lineStrong),
        thickness: const WidgetStatePropertyAll(6),
        radius: Radius.zero,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: p.solid, border: Border.all(color: p.line)),
        textStyle: uMono(p, size: 10, color: p.fg),
        waitDuration: const Duration(milliseconds: 500),
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: p.wash,
    );

enum _Tab { library, settings }

class UltimitPlayer extends ConsumerStatefulWidget {
  const UltimitPlayer({super.key});
  @override
  ConsumerState<UltimitPlayer> createState() => _UltimitPlayerState();
}

class _UltimitPlayerState extends ConsumerState<UltimitPlayer> {
  _Tab _tab = _Tab.library;
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _rootFocus = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    _rootFocus.dispose();
    super.dispose();
  }

  List<Track> _filtered(List<Track> all) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            t.artist.toLowerCase().contains(q) ||
            t.album.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(ultimitSkinProvider);
    final player = ref.read(playerProvider.notifier);
    final keys = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.space): player.togglePlayPause,
      const SingleActivator(LogicalKeyboardKey.mediaPlayPause): player.togglePlayPause,
      const SingleActivator(LogicalKeyboardKey.mediaTrackNext): player.next,
      const SingleActivator(LogicalKeyboardKey.mediaTrackPrevious): player.previous,
      const SingleActivator(LogicalKeyboardKey.arrowRight, control: true): player.next,
      const SingleActivator(LogicalKeyboardKey.arrowLeft, control: true): player.previous,
      const SingleActivator(LogicalKeyboardKey.arrowRight): () => player.seekBy(const Duration(seconds: 5)),
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () => player.seekBy(const Duration(seconds: -5)),
      const SingleActivator(LogicalKeyboardKey.arrowUp, control: true): () =>
          player.setVolume(ref.read(playerProvider).volume + .05),
      const SingleActivator(LogicalKeyboardKey.arrowDown, control: true): () =>
          player.setVolume(ref.read(playerProvider).volume - .05),
      const SingleActivator(LogicalKeyboardKey.keyF, control: true): () {
        setState(() => _tab = _Tab.library);
        _searchFocus.requestFocus();
      },
      const SingleActivator(LogicalKeyboardKey.escape): () {
        if (_query.isNotEmpty) {
          _search.clear();
          setState(() => _query = '');
        }
        _rootFocus.requestFocus();
      },
    };

    return CallbackShortcuts(
      bindings: keys,
      child: Focus(
        focusNode: _rootFocus,
        autofocus: true,
        child: GestureDetector(
          onTap: () => _rootFocus.requestFocus(),
          behavior: HitTestBehavior.translucent,
          child: Scaffold(
            backgroundColor: p.bg1,
            body: DefaultTextStyle(
              style: uUi(p),
              child: Stack(children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [p.bg1, p.bg2],
                      ),
                    ),
                  ),
                ),
                Column(children: [
                  _topBar(p),
                  Expanded(
                    child: LayoutBuilder(builder: (context, c) {
                      final side = c.maxWidth >= 860;
                      return Row(children: [
                        Expanded(
                          child: _tab == _Tab.library ? _LibraryView(p: p, filter: _filtered) : _SettingsView(p: p),
                        ),
                        if (side) SizedBox(width: math.min(340, c.maxWidth * .32), child: _NowPlaying(p: p)),
                      ]);
                    }),
                  ),
                  _Transport(p: p),
                ]),
                Positioned.fill(child: CornerBrackets(color: p.accent.withValues(alpha: .55))),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(UltimitPalette p) {
    final tracks = ref.watch(libraryProvider);
    final scanning = ref.read(libraryProvider.notifier).scanning;
    Widget tab(String label, _Tab t) {
      final on = _tab == t;
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => setState(() => _tab = t),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: on ? p.accent : Colors.transparent, width: 2)),
            ),
            child: Text(label, style: uMono(p, size: 11, color: on ? p.accent : p.dim, spacing: 2.4)),
          ),
        ),
      );
    }

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: p.panel, border: Border(bottom: BorderSide(color: p.line))),
      child: Row(children: [
        NekoEars(color: p.accent, width: 20),
        const SizedBox(width: 12),
        Text('NEKOPLAYER', style: uDisplay(p, size: 11, spacing: 4.2)),
        const SizedBox(width: 28),
        tab('LIBRARY', _Tab.library),
        tab('SETTINGS', _Tab.settings),
        const Spacer(),
        if (_tab == _Tab.library)
          SizedBox(
            width: 240,
            child: UField(
              p: p,
              controller: _search,
              focusNode: _searchFocus,
              hint: 'Search  ctrl+f',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        const SizedBox(width: 16),
        Text(scanning ? 'SCANNING…' : '${tracks.length} TRACKS', style: uMono(p, size: 10, spacing: 2)),
      ]),
    );
  }
}

// ---------------------------------------------------------------- library

class _LibraryView extends ConsumerWidget {
  final UltimitPalette p;
  final List<Track> Function(List<Track>) filter;
  const _LibraryView({required this.p, required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(libraryProvider);
    final lib = ref.read(libraryProvider.notifier);
    final tracks = filter(all);
    final current = ref.watch(playerProvider.select((s) => s.currentTrack?.path));
    final playing = ref.watch(playerProvider.select((s) => s.isPlaying));

    final header = Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
      child: Row(children: [
        SizedBox(width: 40, child: Text('#', style: uMono(p, size: 10, spacing: 2))),
        Expanded(flex: 5, child: Text('TITLE', style: uMono(p, size: 10, spacing: 2))),
        Expanded(flex: 3, child: Text('ARTIST', style: uMono(p, size: 10, spacing: 2))),
        Expanded(flex: 3, child: Text('ALBUM', style: uMono(p, size: 10, spacing: 2))),
        SizedBox(width: 56, child: Text('TIME', textAlign: TextAlign.right, style: uMono(p, size: 10, spacing: 2))),
        const SizedBox(width: 30),
      ]),
    );

    Widget body;
    if (all.isEmpty) {
      body = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          LineCat(color: p.dim, size: 72, asleep: true),
          const SizedBox(height: 18),
          Text(lib.scanning ? 'SCANNING YOUR MUSIC…' : 'NO TRACKS YET', style: uDisplay(p, size: 11, spacing: 4)),
          const SizedBox(height: 8),
          Text('Add a folder of music, or single files.', style: uUi(p, size: 12.5, color: p.dim)),
          const SizedBox(height: 20),
          Row(mainAxisSize: MainAxisSize.min, children: [
            UButton(p: p, label: 'Add folder', icon: UIconKind.folder, primary: true, onTap: lib.pickAndAddFolder),
            const SizedBox(width: 10),
            UButton(p: p, label: 'Add files', icon: UIconKind.addFile, onTap: lib.pickAndAddFiles),
          ]),
        ]),
      );
    } else if (tracks.isEmpty) {
      body = Center(child: Text('NOTHING MATCHES', style: uMono(p, size: 11, spacing: 2.4)));
    } else {
      body = Scrollbar(
        child: ListView.builder(
          itemExtent: 36,
          itemCount: tracks.length,
          itemBuilder: (context, i) => _TrackRow(
            p: p,
            index: i,
            track: tracks[i],
            current: tracks[i].path == current,
            playing: playing,
            onPlay: () => ref.read(playerProvider.notifier).playQueue(tracks, i),
            onRemove: () => lib.removeTrack(tracks[i].id),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 14, 7, 14),
      decoration: BoxDecoration(color: p.panel, border: Border.all(color: p.line)),
      child: Column(children: [
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Text('LIBRARY', style: uDisplay(p, size: 10.5, spacing: 4)),
            const SizedBox(width: 12),
            Expanded(child: Container(height: 1, color: p.line)),
            const SizedBox(width: 12),
            UButton(p: p, label: 'Folder', icon: UIconKind.folder, onTap: lib.pickAndAddFolder),
            const SizedBox(width: 8),
            UButton(p: p, label: 'Files', icon: UIconKind.addFile, onTap: lib.pickAndAddFiles),
          ]),
        ),
        if (tracks.isNotEmpty) header,
        Expanded(child: body),
      ]),
    );
  }
}

class _TrackRow extends StatefulWidget {
  final UltimitPalette p;
  final int index;
  final Track track;
  final bool current, playing;
  final VoidCallback onPlay, onRemove;
  const _TrackRow({
    required this.p,
    required this.index,
    required this.track,
    required this.current,
    required this.playing,
    required this.onPlay,
    required this.onRemove,
  });
  @override
  State<_TrackRow> createState() => _TrackRowState();
}

class _TrackRowState extends State<_TrackRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.p, t = widget.track;
    final cur = widget.current;
    final fg = cur ? p.accent : p.fg;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: widget.onPlay,
        onTap: widget.onPlay,
        child: Container(
          padding: const EdgeInsets.only(left: 14, right: 8),
          decoration: BoxDecoration(
            color: cur ? p.accentWash : _hover ? p.wash : null,
            border: Border(
              left: BorderSide(color: cur ? p.accent : Colors.transparent, width: 2),
              bottom: BorderSide(color: p.line.withValues(alpha: p.line.a * .5)),
            ),
          ),
          child: Row(children: [
            SizedBox(
              width: 40,
              child: cur
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: UIcon(widget.playing ? UIconKind.volume : UIconKind.pause, color: p.accent, size: 13))
                  : Text('${widget.index + 1}'.padLeft(2, '0'), style: uMono(p, size: 11, color: p.dimSoft)),
            ),
            Expanded(
              flex: 5,
              child: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: uUi(p, size: 13, color: fg)),
            ),
            Expanded(
              flex: 3,
              child: Text(t.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: uUi(p, size: 12.5, color: p.dim)),
            ),
            Expanded(
              flex: 3,
              child: Text(t.album, maxLines: 1, overflow: TextOverflow.ellipsis, style: uUi(p, size: 12.5, color: p.dim)),
            ),
            SizedBox(
              width: 56,
              child: Text(t.durationMs == null ? '' : _fmt(t.duration),
                  textAlign: TextAlign.right, style: uMono(p, size: 11, color: p.dim, spacing: 1)),
            ),
            SizedBox(
              width: 30,
              child: _hover
                  ? Tooltip(
                      message: 'Remove from library',
                      child: GestureDetector(
                        onTap: widget.onRemove,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: Center(child: UIcon(UIconKind.close, color: p.dim, size: 11)),
                        ),
                      ),
                    )
                  : null,
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- now playing

class _NowPlaying extends ConsumerWidget {
  final UltimitPalette p;
  const _NowPlaying({required this.p});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(playerProvider.select((s) => s.currentTrack));
    final playing = ref.watch(playerProvider.select((s) => s.isPlaying));
    final queue = ref.watch(playerProvider.select((s) => s.queue));
    final qi = ref.watch(playerProvider.select((s) => s.queueIndex));
    final upNext = track == null ? <Track>[] : queue.skip(qi + 1).take(6).toList();

    return Container(
      margin: const EdgeInsets.fromLTRB(7, 14, 14, 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: p.panel, border: Border.all(color: p.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text(playing ? 'NOW PLAYING' : track == null ? 'IDLE' : 'PAUSED',
              style: uDisplay(p, size: 10.5, spacing: 4, color: playing ? p.accent : p.fg)),
          const SizedBox(width: 12),
          Expanded(child: Container(height: 1, color: p.line)),
        ]),
        const SizedBox(height: 18),
        AspectRatio(aspectRatio: 1, child: _Artwork(p: p, bytes: track?.artworkBytes, asleep: track == null)),
        const SizedBox(height: 16),
        Text(track?.title ?? 'Nothing playing',
            maxLines: 2, overflow: TextOverflow.ellipsis, style: uUi(p, size: 16, weight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(track == null ? 'Pick a track in the library' : track.artist,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: uUi(p, size: 13, color: p.dim)),
        if (track != null)
          Text(track.album.toUpperCase(),
              maxLines: 1, overflow: TextOverflow.ellipsis, style: uMono(p, size: 10, color: p.dimSoft, spacing: 1.8)),
        const SizedBox(height: 14),
        SizedBox(height: 34, child: _Bars(p: p, playing: playing)),
        if (upNext.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('UP NEXT', style: uMono(p, size: 10, spacing: 2.4)),
          const SizedBox(height: 6),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final t in upNext)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text('${t.title}  ·  ${t.artist}',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: uUi(p, size: 12, color: p.dim)),
                  ),
              ],
            ),
          ),
        ] else
          const Spacer(),
      ]),
    );
  }
}

class _Artwork extends StatelessWidget {
  final UltimitPalette p;
  final Uint8List? bytes;
  final bool asleep;
  const _Artwork({required this.p, required this.bytes, required this.asleep});

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        ChamferBox(
          cut: 14,
          fill: p.wash,
          stroke: p.line,
          child: bytes == null
              ? Center(child: LineCat(color: p.dim, size: 84, asleep: asleep))
              : Image.memory(bytes!, fit: BoxFit.cover, gaplessPlayback: true),
        ),
        CornerBrackets(color: p.accent.withValues(alpha: .8), len: 12, inset: -4),
      ]);
}

/// Level bars in the accent. Like the classic visualizer it animates while
/// playing rather than analysing the audio.
class _Bars extends StatefulWidget {
  final UltimitPalette p;
  final bool playing;
  const _Bars({required this.p, required this.playing});
  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> with SingleTickerProviderStateMixin {
  static const _n = 36;
  late final AnimationController _c;
  final _rng = math.Random();
  final _h = List<double>.filled(_n, .04);
  final _t = List<double>.filled(_n, .04);

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 90))
      ..addListener(_tick)
      ..repeat();
  }

  void _tick() {
    var moving = false;
    for (var i = 0; i < _n; i++) {
      if (widget.playing) {
        if (_rng.nextDouble() < .3) _t[i] = .12 + _rng.nextDouble() * .88 * (1 - (i / _n) * .45);
        _h[i] += (_t[i] - _h[i]) * .3;
        moving = true;
      } else if (_h[i] > .041) {
        _h[i] = math.max(.04, _h[i] * .86);
        moving = true;
      }
    }
    if (moving) setState(() {});
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _BarsPainter(widget.p, List.of(_h)), size: Size.infinite);
}

class _BarsPainter extends CustomPainter {
  final UltimitPalette p;
  final List<double> h;
  const _BarsPainter(this.p, this.h);
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width / h.length;
    for (var i = 0; i < h.length; i++) {
      final bh = math.max(1.0, h[i] * s.height);
      canvas.drawRect(Rect.fromLTWH(i * w, s.height - bh, math.max(1, w - 3), bh),
          Paint()..color = p.accent.withValues(alpha: .35 + .65 * h[i]));
    }
    canvas.drawRect(Rect.fromLTWH(0, s.height - 1, s.width, 1), Paint()..color = p.line);
  }

  @override
  bool shouldRepaint(_BarsPainter o) => true;
}

// ---------------------------------------------------------------- transport

class _Transport extends ConsumerStatefulWidget {
  final UltimitPalette p;
  const _Transport({required this.p});
  @override
  ConsumerState<_Transport> createState() => _TransportState();
}

class _TransportState extends ConsumerState<_Transport> {
  double? _seekPreview;
  double _lastVolume = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final s = ref.watch(playerProvider);
    final n = ref.read(playerProvider.notifier);
    final progress = _seekPreview ?? s.progress;
    final shownPos = _seekPreview == null ? s.position : s.duration * _seekPreview!;

    return Container(
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: p.panel, border: Border(top: BorderSide(color: p.line))),
      child: Row(children: [
        UIconButton(p: p, icon: UIconKind.prev, onTap: n.previous, tooltip: 'Previous  ctrl+←'),
        const SizedBox(width: 8),
        UIconButton(
          p: p,
          icon: s.isPlaying ? UIconKind.pause : UIconKind.play,
          size: 44,
          primary: true,
          onTap: n.togglePlayPause,
          tooltip: s.isPlaying ? 'Pause  space' : 'Play  space',
        ),
        const SizedBox(width: 8),
        UIconButton(p: p, icon: UIconKind.next, onTap: n.next, tooltip: 'Next  ctrl+→'),
        const SizedBox(width: 22),
        SizedBox(
          width: 52,
          child: Text(_fmt(shownPos), textAlign: TextAlign.right, style: uMono(p, size: 11, color: p.fg, spacing: 1)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: USlider(
            p: p,
            value: progress.isNaN ? 0 : progress.clamp(0.0, 1.0),
            onChanged: s.duration == Duration.zero ? null : (v) => setState(() => _seekPreview = v),
            onChangeEnd: s.duration == Duration.zero
                ? null
                : (v) {
                    n.seek(v);
                    setState(() => _seekPreview = null);
                  },
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(width: 52, child: Text(_fmt(s.duration), style: uMono(p, size: 11, spacing: 1))),
        const SizedBox(width: 18),
        UIconButton(p: p, icon: UIconKind.shuffle, active: s.shuffled, onTap: n.toggleShuffle, tooltip: 'Shuffle'),
        const SizedBox(width: 8),
        UIconButton(
          p: p,
          icon: s.loopMode == LoopMode.one ? UIconKind.repeatOne : UIconKind.repeat,
          active: s.loopMode != LoopMode.off,
          onTap: n.cycleLoop,
          tooltip: switch (s.loopMode) {
            LoopMode.off => 'Repeat: off',
            LoopMode.all => 'Repeat: all',
            LoopMode.one => 'Repeat: this track',
          },
        ),
        const SizedBox(width: 18),
        UIconButton(
          p: p,
          icon: s.volume == 0 ? UIconKind.mute : UIconKind.volume,
          size: 30,
          tooltip: s.volume == 0 ? 'Unmute' : 'Mute',
          onTap: () {
            if (s.volume > 0) {
              _lastVolume = s.volume;
              n.setVolume(0);
            } else {
              n.setVolume(_lastVolume == 0 ? 1 : _lastVolume);
            }
          },
        ),
        const SizedBox(width: 6),
        SizedBox(width: 100, child: USlider(p: p, value: s.volume, onChanged: (v) => n.setVolume(v))),
      ]),
    );
  }
}

// ---------------------------------------------------------------- settings

class _SettingsView extends ConsumerWidget {
  final UltimitPalette p;
  const _SettingsView({required this.p});

  Widget _section(String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.only(bottom: 26),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(title, style: uDisplay(p, size: 10.5, spacing: 4)),
            const SizedBox(width: 12),
            Expanded(child: Container(height: 1, color: p.line)),
          ]),
          const SizedBox(height: 14),
          ...children,
        ]),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(libraryProvider);
    final lib = ref.read(libraryProvider.notifier);
    final look = ref.watch(lookProvider);

    Widget choice(String label, String value) {
      final on = look == value;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: on
            ? UButton(p: p, label: label, primary: true, onTap: () {})
            : UButton(p: p, label: label, onTap: () => ref.read(lookProvider.notifier).set(value)),
      );
    }

    Widget key(String k, String what) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            SizedBox(width: 150, child: Text(k.toUpperCase(), style: uMono(p, size: 10.5, color: p.fg, spacing: 1.6))),
            Text(what, style: uUi(p, size: 12.5, color: p.dim)),
          ]),
        );

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 14, 7, 14),
      decoration: BoxDecoration(color: p.panel, border: Border.all(color: p.line)),
      child: ListView(padding: const EdgeInsets.all(22), children: [
        _section('LIBRARY FOLDERS', [
          if (lib.folders.isEmpty)
            Text('No folders yet.', style: uUi(p, size: 12.5, color: p.dim)),
          for (final f in lib.folders)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
              child: Row(children: [
                UIcon(UIconKind.folder, color: p.dim, size: 14),
                const SizedBox(width: 10),
                Expanded(child: Text(f, style: uMono(p, size: 11.5, color: p.fg, spacing: .4))),
                UButton(p: p, label: 'Remove', onTap: () => lib.removeFolder(f)),
              ]),
            ),
          const SizedBox(height: 14),
          Row(children: [
            UButton(p: p, label: 'Add folder', icon: UIconKind.folder, onTap: lib.pickAndAddFolder),
            const SizedBox(width: 8),
            UButton(p: p, label: 'Rescan', icon: UIconKind.rescan, onTap: lib.rescan),
          ]),
          const SizedBox(height: 10),
          Text('Folders are scanned again each time NekoPlayer starts. Music you open from DATA plays '
              'without being added here.', style: uUi(p, size: 12, color: p.dimSoft)),
        ]),
        _section('LOOK', [
          Row(children: [choice('Auto', 'auto'), choice('Ultimit', 'ultimit'), choice('Neko classic', 'neko')]),
          const SizedBox(height: 10),
          Text('Auto uses the Ultimit look on an Ultimit desktop and follows its skin and accent.',
              style: uUi(p, size: 12, color: p.dimSoft)),
        ]),
        _section('KEYS', [
          key('Space', 'Play / pause'),
          key('← / →', 'Back / forward 5 seconds'),
          key('Ctrl + ← / →', 'Previous / next track'),
          key('Ctrl + ↑ / ↓', 'Volume'),
          key('Ctrl + F', 'Search the library'),
        ]),
      ]),
    );
  }
}
