import 'package:flutter/material.dart';
import '../../../models/neko_skin.dart';

class RetroButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final NekoSkin skin;
  final double size;

  const RetroButton({
    super.key,
    required this.child,
    required this.skin,
    this.onPressed,
    this.size = 40,
  });

  @override
  State<RetroButton> createState() => _RetroButtonState();
}

class _RetroButtonState extends State<RetroButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: _pressed ? widget.skin.accent.withOpacity(0.3) : widget.skin.surface,
          border: Border.all(color: widget.skin.accent, width: 1),
          borderRadius: BorderRadius.circular(widget.skin.borderRadius),
          boxShadow: _pressed
              ? []
              : [
                  BoxShadow(color: widget.skin.accent.withOpacity(0.4), blurRadius: 4, spreadRadius: 0),
                ],
        ),
        child: Center(child: widget.child),
      ),
    );
  }
}
