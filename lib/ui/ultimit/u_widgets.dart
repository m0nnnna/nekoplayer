import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/ultimit/ultimit_theme.dart';

// Building blocks of the Ultimit look: chamfered boxes and buttons, thin-line
// icons, letter-spaced mono labels, slim sliders and window-corner brackets.

TextStyle uMono(UltimitPalette p, {double size = 11, Color? color, double spacing = 1.6}) => TextStyle(
      fontFamily: UltimitFonts.mono,
      fontFamilyFallback: UltimitFonts.fallback,
      fontSize: size,
      letterSpacing: spacing,
      color: color ?? p.dim,
      height: 1.2,
    );

TextStyle uUi(UltimitPalette p, {double size = 13, Color? color, FontWeight weight = FontWeight.w400}) => TextStyle(
      fontFamily: UltimitFonts.ui,
      fontFamilyFallback: UltimitFonts.fallback,
      fontSize: size,
      fontWeight: weight,
      color: color ?? p.fg,
      height: 1.25,
    );

TextStyle uDisplay(UltimitPalette p, {double size = 12, Color? color, double spacing = 4}) => TextStyle(
      fontFamily: UltimitFonts.display,
      fontFamilyFallback: UltimitFonts.fallback,
      fontSize: size,
      letterSpacing: spacing,
      color: color ?? p.fg,
      height: 1.3,
    );

/// A rectangle with the top-right and bottom-left corners cut off.
Path chamferPath(Size s, double cut) => Path()
  ..moveTo(0, 0)
  ..lineTo(s.width - cut, 0)
  ..lineTo(s.width, cut)
  ..lineTo(s.width, s.height)
  ..lineTo(cut, s.height)
  ..lineTo(0, s.height - cut)
  ..close();

class _ChamferPainter extends CustomPainter {
  final Color? fill;
  final Color? stroke;
  final double cut;
  const _ChamferPainter({this.fill, this.stroke, required this.cut});

  @override
  void paint(Canvas canvas, Size size) {
    final path = chamferPath(size, cut);
    if (fill != null) canvas.drawPath(path, Paint()..color = fill!);
    if (stroke != null) {
      final inset = chamferPath(Size(size.width - 1, size.height - 1), cut).shift(const Offset(.5, .5));
      canvas.drawPath(inset, Paint()
        ..color = stroke!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1);
    }
  }

  @override
  bool shouldRepaint(_ChamferPainter o) => o.fill != fill || o.stroke != stroke || o.cut != cut;
}

class ChamferBox extends StatelessWidget {
  final Widget child;
  final Color? fill;
  final Color? stroke;
  final double cut;
  final EdgeInsetsGeometry padding;
  const ChamferBox({super.key, required this.child, this.fill, this.stroke, this.cut = 7, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _ChamferPainter(fill: fill, stroke: stroke, cut: cut),
        child: ClipPath(
          clipper: _ChamferClipper(cut),
          child: Padding(padding: padding, child: child),
        ),
      );
}

class _ChamferClipper extends CustomClipper<Path> {
  final double cut;
  const _ChamferClipper(this.cut);
  @override
  Path getClip(Size size) => chamferPath(size, cut);
  @override
  bool shouldReclip(_ChamferClipper o) => o.cut != cut;
}

/// Hover/press state for the custom buttons below.
class _Hover extends StatefulWidget {
  final Widget Function(bool hover, bool down) builder;
  final VoidCallback? onTap;
  final String? tooltip;
  const _Hover({required this.builder, this.onTap, this.tooltip});
  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool _hover = false, _down = false;
  @override
  Widget build(BuildContext context) {
    Widget w = MouseRegion(
      cursor: widget.onTap == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = _down = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: widget.builder(_hover, _down),
      ),
    );
    if (widget.tooltip != null) w = Tooltip(message: widget.tooltip!, child: w);
    return w;
  }
}

/// Chamfered text button: thin line, mono caps. [primary] fills it with the accent.
class UButton extends StatelessWidget {
  final UltimitPalette p;
  final String label;
  final UIconKind? icon;
  final VoidCallback? onTap;
  final bool primary;
  const UButton({super.key, required this.p, required this.label, this.icon, this.onTap, this.primary = false});

  @override
  Widget build(BuildContext context) => _Hover(
        onTap: onTap,
        builder: (hover, down) {
          final fg = primary ? p.onAccent : (hover ? p.fg : p.fg.withValues(alpha: .86));
          final fill = primary
              ? (down ? p.accent.withValues(alpha: .8) : p.accent)
              : (down ? p.wash2 : hover ? p.wash : null);
          return ChamferBox(
            fill: fill,
            stroke: primary ? null : (hover ? p.accent : p.lineStrong),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[UIcon(icon!, color: fg, size: 13), const SizedBox(width: 8)],
              Text(label.toUpperCase(), style: uMono(p, size: 10.5, color: fg, spacing: 1.8)),
            ]),
          );
        },
      );
}

/// Square chamfered icon button for the transport; [active] lights it in the accent,
/// [primary] fills it (play/pause).
class UIconButton extends StatelessWidget {
  final UltimitPalette p;
  final UIconKind icon;
  final VoidCallback? onTap;
  final double size;
  final bool active;
  final bool primary;
  final String? tooltip;
  const UIconButton({
    super.key,
    required this.p,
    required this.icon,
    this.onTap,
    this.size = 34,
    this.active = false,
    this.primary = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) => _Hover(
        onTap: onTap,
        tooltip: tooltip,
        builder: (hover, down) {
          final color = primary ? p.onAccent : active ? p.accent : hover ? p.fg : p.fg.withValues(alpha: .78);
          final fill = primary
              ? (down ? p.accent.withValues(alpha: .8) : hover ? Color.lerp(p.accent, p.fg, .12) : p.accent)
              : (down ? p.wash2 : hover ? p.wash : null);
          return SizedBox(
            width: size,
            height: size,
            child: ChamferBox(
              cut: size / 5,
              fill: fill,
              stroke: primary ? null : (active || hover ? p.accent.withValues(alpha: active ? .9 : .6) : p.line),
              child: Center(child: UIcon(icon, color: color, size: size * .42)),
            ),
          );
        },
      );
}

/// Text field in the Ultimit look (search).
class UField extends StatelessWidget {
  final UltimitPalette p;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String>? onChanged;
  const UField({super.key, required this.p, required this.controller, this.focusNode, this.hint = '', this.onChanged});

  @override
  Widget build(BuildContext context) => ChamferBox(
        stroke: p.line,
        fill: p.wash,
        cut: 6,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(children: [
          UIcon(UIconKind.search, color: p.dim, size: 12),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              cursorColor: p.accent,
              cursorWidth: 1,
              style: uUi(p, size: 12.5),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint.toUpperCase(),
                hintStyle: uMono(p, size: 10.5, color: p.dimSoft, spacing: 1.8),
                contentPadding: const EdgeInsets.symmetric(vertical: 9),
              ),
            ),
          ),
        ]),
      );
}

/// Slim slider: a 2 px line, the accent fill and a small square handle.
class USlider extends StatefulWidget {
  final UltimitPalette p;
  final double value; // 0..1
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  const USlider({super.key, required this.p, required this.value, this.onChanged, this.onChangeEnd});
  @override
  State<USlider> createState() => _USliderState();
}

class _USliderState extends State<USlider> {
  bool _hover = false;
  double? _drag;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        double at(Offset o) => (o.dx / c.maxWidth).clamp(0.0, 1.0);
        final v = (_drag ?? widget.value).clamp(0.0, 1.0);
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) {
              widget.onChanged?.call(at(d.localPosition));
              widget.onChangeEnd?.call(at(d.localPosition));
            },
            onHorizontalDragStart: (d) => setState(() => _drag = at(d.localPosition)),
            onHorizontalDragUpdate: (d) {
              setState(() => _drag = at(d.localPosition));
              widget.onChanged?.call(_drag!);
            },
            onHorizontalDragEnd: (_) {
              if (_drag != null) widget.onChangeEnd?.call(_drag!);
              setState(() => _drag = null);
            },
            child: SizedBox(
              height: 22,
              child: CustomPaint(painter: _SliderPainter(widget.p, v, _hover || _drag != null)),
            ),
          ),
        );
      });
}

class _SliderPainter extends CustomPainter {
  final UltimitPalette p;
  final double v;
  final bool hot;
  const _SliderPainter(this.p, this.v, this.hot);

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final x = size.width * v;
    canvas.drawRect(Rect.fromLTWH(0, y - 1, size.width, 2), Paint()..color = p.line);
    canvas.drawRect(Rect.fromLTWH(0, y - 1, x, 2), Paint()..color = p.accent);
    final h = hot ? 10.0 : 6.0;
    canvas.drawRect(Rect.fromCenter(center: Offset(x.clamp(h / 2, size.width - h / 2), y), width: h, height: h),
        Paint()..color = hot ? p.accent : p.fg);
  }

  @override
  bool shouldRepaint(_SliderPainter o) => o.v != v || o.hot != hot || o.p != p;
}

/// The four corner brackets Ultimit draws around app windows.
class CornerBrackets extends StatelessWidget {
  final Color color;
  final double len;
  final double inset;
  const CornerBrackets({super.key, required this.color, this.len = 14, this.inset = 5});
  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: CustomPaint(painter: _BracketPainter(color, len, inset), size: Size.infinite));
}

class _BracketPainter extends CustomPainter {
  final Color color;
  final double len, inset;
  const _BracketPainter(this.color, this.len, this.inset);
  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final l = inset + .5, t = inset + .5, r = s.width - inset - .5, b = s.height - inset - .5;
    canvas.drawPath(
        Path()
          ..moveTo(l, t + len)..lineTo(l, t)..lineTo(l + len, t)
          ..moveTo(r - len, t)..lineTo(r, t)..lineTo(r, t + len)
          ..moveTo(r, b - len)..lineTo(r, b)..lineTo(r - len, b)
          ..moveTo(l + len, b)..lineTo(l, b)..lineTo(l, b - len),
        paint);
  }

  @override
  bool shouldRepaint(_BracketPainter o) => o.color != color;
}

/// The neko, small: two ears in the accent before the wordmark (as in NekoMail).
class NekoEars extends StatelessWidget {
  final Color color;
  final double width;
  const NekoEars({super.key, required this.color, this.width = 20});
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(width, width * .47), painter: _EarsPainter(color));
}

class _EarsPainter extends CustomPainter {
  final Color color;
  const _EarsPainter(this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final pts = [
      [0, 1], [0, 0], [.38, .7], [.62, .7], [1, 0], [1, 1], [.88, 1], [.88, .38], [.62, 1], [.38, 1], [.12, .38], [.12, 1]
    ];
    final path = Path()..moveTo(pts[0][0] * w, pts[0][1] * h);
    for (final q in pts.skip(1)) {
      path.lineTo(q[0] * w, q[1] * h);
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_EarsPainter o) => o.color != color;
}

/// Thin-line cat face for empty states and tracks without cover art.
class LineCat extends StatelessWidget {
  final Color color;
  final double size;
  final bool asleep;
  const LineCat({super.key, required this.color, this.size = 64, this.asleep = false});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _CatPainter(color, asleep));
}

class _CatPainter extends CustomPainter {
  final Color color;
  final bool asleep;
  const _CatPainter(this.color, this.asleep);
  @override
  void paint(Canvas canvas, Size s) {
    final u = s.width / 64;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, 1.3 * u)
      ..strokeJoin = StrokeJoin.miter;
    canvas.drawPath(
        Path()
          ..moveTo(12 * u, 50 * u)
          ..lineTo(12 * u, 14 * u)
          ..lineTo(24 * u, 24 * u)
          ..lineTo(40 * u, 24 * u)
          ..lineTo(52 * u, 14 * u)
          ..lineTo(52 * u, 50 * u)
          ..lineTo(44 * u, 56 * u)
          ..lineTo(20 * u, 56 * u)
          ..close(),
        paint);
    if (asleep) {
      canvas.drawLine(Offset(21 * u, 38 * u), Offset(28 * u, 38 * u), paint);
      canvas.drawLine(Offset(36 * u, 38 * u), Offset(43 * u, 38 * u), paint);
    } else {
      final dot = Paint()..color = color;
      canvas.drawRect(Rect.fromCenter(center: Offset(25 * u, 37 * u), width: 3 * u, height: 4 * u), dot);
      canvas.drawRect(Rect.fromCenter(center: Offset(39 * u, 37 * u), width: 3 * u, height: 4 * u), dot);
    }
    canvas.drawPath(Path()..moveTo(30 * u, 45 * u)..lineTo(32 * u, 47 * u)..lineTo(34 * u, 45 * u), paint);
    for (final y in [44.0, 48.0]) {
      canvas.drawLine(Offset(4 * u, y * u), Offset(18 * u, (y - 1) * u), paint);
      canvas.drawLine(Offset(60 * u, y * u), Offset(46 * u, (y - 1) * u), paint);
    }
  }

  @override
  bool shouldRepaint(_CatPainter o) => o.color != color || o.asleep != asleep;
}

enum UIconKind { play, pause, prev, next, shuffle, repeat, repeatOne, volume, mute, folder, addFile, close, search, note, rescan }

/// Thin-line icons (1.4 px strokes on a 24-unit grid), drawn rather than taken
/// from Material so they match the rail's icons.
class UIcon extends StatelessWidget {
  final UIconKind kind;
  final Color color;
  final double size;
  const UIcon(this.kind, {super.key, required this.color, this.size = 16});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _IconPainter(kind, color));
}

class _IconPainter extends CustomPainter {
  final UIconKind kind;
  final Color color;
  const _IconPainter(this.kind, this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final u = s.width / 24;
    canvas.scale(u);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 / u.clamp(.5, 1.0)
      ..strokeCap = StrokeCap.square;
    final fill = Paint()..color = color;
    Path poly(List<List<double>> pts, {bool close = false}) {
      final p = Path()..moveTo(pts[0][0], pts[0][1]);
      for (final q in pts.skip(1)) {
        p.lineTo(q[0], q[1]);
      }
      if (close) p.close();
      return p;
    }

    switch (kind) {
      case UIconKind.play:
        canvas.drawPath(poly([[7, 4], [20, 12], [7, 20]], close: true), fill);
      case UIconKind.pause:
        canvas.drawRect(const Rect.fromLTWH(6, 4, 4, 16), fill);
        canvas.drawRect(const Rect.fromLTWH(14, 4, 4, 16), fill);
      case UIconKind.prev:
        canvas.drawPath(poly([[19, 5], [9, 12], [19, 19]], close: true), fill);
        canvas.drawRect(const Rect.fromLTWH(5, 5, 2, 14), fill);
      case UIconKind.next:
        canvas.drawPath(poly([[5, 5], [15, 12], [5, 19]], close: true), fill);
        canvas.drawRect(const Rect.fromLTWH(17, 5, 2, 14), fill);
      case UIconKind.shuffle:
        canvas.drawPath(poly([[3, 7], [8, 7], [16, 17], [21, 17]]), line);
        canvas.drawPath(poly([[3, 17], [8, 17], [16, 7], [21, 7]]), line);
        canvas.drawPath(poly([[18, 4], [21, 7], [18, 10]]), line);
        canvas.drawPath(poly([[18, 14], [21, 17], [18, 20]]), line);
      case UIconKind.repeat:
      case UIconKind.repeatOne:
        canvas.drawPath(poly([[4, 13], [4, 7], [19, 7]]), line);
        canvas.drawPath(poly([[16, 4], [19, 7], [16, 10]]), line);
        canvas.drawPath(poly([[20, 11], [20, 17], [5, 17]]), line);
        canvas.drawPath(poly([[8, 14], [5, 17], [8, 20]]), line);
        if (kind == UIconKind.repeatOne) canvas.drawRect(const Rect.fromLTWH(11, 10, 2, 5), fill);
      case UIconKind.volume:
      case UIconKind.mute:
        canvas.drawPath(poly([[3, 9], [7, 9], [12, 5], [12, 19], [7, 15], [3, 15]], close: true), line);
        if (kind == UIconKind.volume) {
          canvas.drawPath(poly([[15, 9], [17, 12], [15, 15]]), line);
          canvas.drawPath(poly([[18, 6], [21, 12], [18, 18]]), line);
        } else {
          canvas.drawLine(const Offset(15, 9), const Offset(21, 15), line);
          canvas.drawLine(const Offset(21, 9), const Offset(15, 15), line);
        }
      case UIconKind.folder:
        canvas.drawPath(poly([[3, 6], [9, 6], [11, 8], [21, 8], [21, 18], [3, 18]], close: true), line);
      case UIconKind.addFile:
        canvas.drawPath(poly([[6, 3], [14, 3], [18, 7], [18, 21], [6, 21]], close: true), line);
        canvas.drawLine(const Offset(12, 10), const Offset(12, 17), line);
        canvas.drawLine(const Offset(8.5, 13.5), const Offset(15.5, 13.5), line);
      case UIconKind.close:
        canvas.drawLine(const Offset(6, 6), const Offset(18, 18), line);
        canvas.drawLine(const Offset(18, 6), const Offset(6, 18), line);
      case UIconKind.search:
        canvas.drawRect(const Rect.fromLTWH(4, 4, 11, 11), line);
        canvas.drawLine(const Offset(15, 15), const Offset(20, 20), line);
      case UIconKind.note:
        canvas.drawPath(poly([[9, 17], [9, 5], [19, 3], [19, 15]]), line);
        canvas.drawRect(const Rect.fromLTWH(4, 15, 5, 4), fill);
        canvas.drawRect(const Rect.fromLTWH(14, 13, 5, 4), fill);
      case UIconKind.rescan:
        canvas.drawPath(poly([[19, 9], [17, 5], [7, 5], [4, 9], [4, 15], [7, 19], [17, 19], [20, 15]]), line);
        canvas.drawPath(poly([[20, 4], [19, 9], [14, 8]]), line);
    }
  }

  @override
  bool shouldRepaint(_IconPainter o) => o.kind != kind || o.color != color;
}
