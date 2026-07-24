import 'dart:math';
import 'package:flutter/material.dart';
import '../../../models/neko_skin.dart';

// Fake visualizer — animates bars to give the 2000s winamp feel.
// Real FFT analysis would require platform audio channel work post-MVP.
class RetroVisualizer extends StatefulWidget {
  final bool isPlaying;
  final NekoSkin skin;
  final int barCount;

  const RetroVisualizer({
    super.key,
    required this.isPlaying,
    required this.skin,
    this.barCount = 20,
  });

  @override
  State<RetroVisualizer> createState() => _RetroVisualizerState();
}

class _RetroVisualizerState extends State<RetroVisualizer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final _rng = Random();
  late List<double> _heights;
  late List<double> _targets;

  @override
  void initState() {
    super.initState();
    _heights = List.filled(widget.barCount, 0.1);
    _targets = List.filled(widget.barCount, 0.1);
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 80))
      ..addListener(_tick)
      ..repeat();
  }

  void _tick() {
    if (!mounted) return;
    setState(() {
      for (int i = 0; i < _heights.length; i++) {
        if (widget.isPlaying) {
          if (_rng.nextDouble() < 0.3) {
            _targets[i] = 0.1 + _rng.nextDouble() * 0.9;
          }
          _heights[i] = _heights[i] + (_targets[i] - _heights[i]) * 0.25;
        } else {
          _heights[i] = _heights[i] * 0.88;
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(widget.barCount, (i) {
        final h = _heights[i];
        final color = Color.lerp(widget.skin.accent.withOpacity(0.4), widget.skin.accent, h)!;
        return Container(
          width: 4,
          height: h * 60,
          color: color,
        );
      }),
    );
  }
}
