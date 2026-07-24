import 'package:flutter/material.dart';
import '../../../models/neko_skin.dart';

class RetroProgressBar extends StatelessWidget {
  final double progress;
  final NekoSkin skin;
  final ValueChanged<double>? onSeek;

  const RetroProgressBar({
    super.key,
    required this.progress,
    required this.skin,
    this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTapDown: (d) => onSeek?.call(d.localPosition.dx / constraints.maxWidth),
          onHorizontalDragUpdate: (d) => onSeek?.call((d.localPosition.dx / constraints.maxWidth).clamp(0.0, 1.0)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: skin.progressTrack,
                  border: Border.all(color: skin.accent.withOpacity(0.5), width: 1),
                ),
                child: Row(
                  children: [
                    Flexible(
                      flex: (progress * 1000).round(),
                      child: Container(color: skin.progressFill),
                    ),
                    Flexible(
                      flex: ((1 - progress) * 1000).round(),
                      child: const SizedBox(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
