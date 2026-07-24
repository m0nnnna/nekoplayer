import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

enum NekoState { idle, dancing, sleeping }

class NekoMascot extends StatefulWidget {
  final NekoState nekoState;
  final double size;

  const NekoMascot({super.key, required this.nekoState, this.size = 120});

  @override
  State<NekoMascot> createState() => _NekoMascotState();
}

class _NekoMascotState extends State<NekoMascot> with SingleTickerProviderStateMixin {
  late AnimationController _fallbackController;

  @override
  void initState() {
    super.initState();
    _fallbackController = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _fallbackController.dispose();
    super.dispose();
  }

  String get _animationAsset {
    return switch (widget.nekoState) {
      NekoState.idle => 'assets/animations/neko_idle.json',
      NekoState.dancing => 'assets/animations/neko_dance.json',
      NekoState.sleeping => 'assets/animations/neko_sleep.json',
    };
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Lottie.asset(
        _animationAsset,
        repeat: true,
        animate: true,
        errorBuilder: (context, error, stack) => _FallbackNeko(
          nekoState: widget.nekoState,
          size: widget.size,
        ),
      ),
    );
  }
}

// Drawn fallback neko used until Lottie animation assets are added.
class _FallbackNeko extends StatefulWidget {
  final NekoState nekoState;
  final double size;
  const _FallbackNeko({required this.nekoState, required this.size});

  @override
  State<_FallbackNeko> createState() => _FallbackNekoState();
}

class _FallbackNekoState extends State<_FallbackNeko> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _bounce;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _bounce = Tween(begin: -4.0, end: 4.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounce,
      builder: (context, child) {
        final offset = widget.nekoState == NekoState.dancing ? _bounce.value : 0.0;
        return Transform.translate(
          offset: Offset(0, offset),
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _NekoPainter(state: widget.nekoState),
          ),
        );
      },
    );
  }
}

class _NekoPainter extends CustomPainter {
  final NekoState state;
  const _NekoPainter({required this.state});

  @override
  void paint(Canvas canvas, Size size) {
    final pink = Paint()..color = const Color(0xFFFF69B4);
    final white = Paint()..color = const Color(0xFFFFE4E1);
    final dark = Paint()..color = const Color(0xFF1A0A1E);
    final cx = size.width / 2;
    final cy = size.height / 2 + 10;
    final r = size.width * 0.32;

    // Ears
    final earPink = Paint()..color = const Color(0xFFFF69B4);
    canvas.drawPath(
      Path()
        ..moveTo(cx - r * 0.6, cy - r * 0.8)
        ..lineTo(cx - r * 0.2, cy - r * 1.4)
        ..lineTo(cx, cy - r * 0.7)
        ..close(),
      white,
    );
    canvas.drawPath(
      Path()
        ..moveTo(cx - r * 0.5, cy - r * 0.85)
        ..lineTo(cx - r * 0.22, cy - r * 1.25)
        ..lineTo(cx - r * 0.05, cy - r * 0.75)
        ..close(),
      earPink,
    );
    canvas.drawPath(
      Path()
        ..moveTo(cx + r * 0.6, cy - r * 0.8)
        ..lineTo(cx + r * 0.2, cy - r * 1.4)
        ..lineTo(cx, cy - r * 0.7)
        ..close(),
      white,
    );
    canvas.drawPath(
      Path()
        ..moveTo(cx + r * 0.5, cy - r * 0.85)
        ..lineTo(cx + r * 0.22, cy - r * 1.25)
        ..lineTo(cx + r * 0.05, cy - r * 0.75)
        ..close(),
      earPink,
    );

    // Head
    canvas.drawCircle(Offset(cx, cy), r, white);

    // Eyes
    if (state == NekoState.sleeping) {
      // Closed eyes (curved lines)
      final eyePaint = Paint()
        ..color = dark.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawArc(Rect.fromCenter(center: Offset(cx - r * 0.35, cy - r * 0.1), width: r * 0.4, height: r * 0.25), 0, 3.14, false, eyePaint);
      canvas.drawArc(Rect.fromCenter(center: Offset(cx + r * 0.35, cy - r * 0.1), width: r * 0.4, height: r * 0.25), 0, 3.14, false, eyePaint);
    } else {
      // Open eyes
      canvas.drawCircle(Offset(cx - r * 0.35, cy - r * 0.1), r * 0.15, dark);
      canvas.drawCircle(Offset(cx + r * 0.35, cy - r * 0.1), r * 0.15, dark);
      // Shine
      canvas.drawCircle(Offset(cx - r * 0.3, cy - r * 0.15), r * 0.05, white);
      canvas.drawCircle(Offset(cx + r * 0.4, cy - r * 0.15), r * 0.05, white);
    }

    // Nose
    canvas.drawCircle(Offset(cx, cy + r * 0.1), r * 0.06, pink);

    // Mouth
    final mouthPaint = Paint()
      ..color = dark.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    if (state == NekoState.dancing) {
      // Happy open mouth
      canvas.drawArc(Rect.fromCenter(center: Offset(cx, cy + r * 0.25), width: r * 0.5, height: r * 0.25), 0, 3.14, false, mouthPaint);
    } else {
      canvas.drawLine(Offset(cx - r * 0.1, cy + r * 0.25), Offset(cx, cy + r * 0.22), mouthPaint);
      canvas.drawLine(Offset(cx, cy + r * 0.22), Offset(cx + r * 0.1, cy + r * 0.25), mouthPaint);
    }

    // Whiskers
    canvas.drawLine(Offset(cx - r * 0.15, cy + r * 0.1), Offset(cx - r, cy), mouthPaint);
    canvas.drawLine(Offset(cx - r * 0.15, cy + r * 0.15), Offset(cx - r, cy + r * 0.15), mouthPaint);
    canvas.drawLine(Offset(cx + r * 0.15, cy + r * 0.1), Offset(cx + r, cy), mouthPaint);
    canvas.drawLine(Offset(cx + r * 0.15, cy + r * 0.15), Offset(cx + r, cy + r * 0.15), mouthPaint);

    // Blush cheeks
    canvas.drawCircle(Offset(cx - r * 0.6, cy + r * 0.1), r * 0.15, pink..color = const Color(0x55FF69B4));
    canvas.drawCircle(Offset(cx + r * 0.6, cy + r * 0.1), r * 0.15, pink..color = const Color(0x55FF69B4));
  }

  @override
  bool shouldRepaint(_NekoPainter old) => old.state != state;
}
