import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// The chunky "toy button": thick border, hard shadow, presses down when tapped.
/// Pass [semanticLabel] on icon-only buttons so screen readers can say what it does.
class ToyButton extends StatefulWidget {
  const ToyButton({
    super.key,
    required this.child,
    this.onTap,
    this.color = AppColors.card,
    this.circle = false,
    this.size,
    this.radius = AppRadius.xl,
    this.minHeight,
    this.borderWidth = AppBorder.normal,
    this.depth = AppShadow.normal,
    this.padding = const EdgeInsets.symmetric(horizontal: 19, vertical: 13),
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final bool circle;
  final double? size;
  final double radius;
  final double? minHeight;
  final double borderWidth; // thickness of the navy border
  final double depth; // how tall the hard shadow is
  final EdgeInsets padding;
  final String? semanticLabel;

  @override
  State<ToyButton> createState() => _ToyButtonState();
}

class _ToyButtonState extends State<ToyButton> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final pressed = _down && enabled;
    final pressedShadow = widget.depth / 3;
    final shadow = pressed ? pressedShadow : widget.depth;
    // Keep every button at least 48px tall/wide so small fingers can hit it.
    final minSide = widget.circle ? null : AppSize.minTap;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      container: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact(); // a tiny buzz on phones
                widget.onTap!();
              }
            : null,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          transform: Matrix4.translationValues(
            0,
            pressed ? widget.depth - pressedShadow : 0,
            0,
          ),
          width: widget.size,
          height: widget.size,
          constraints: BoxConstraints(
            minHeight: widget.minHeight ?? minSide ?? 0,
            minWidth: minSide ?? 0,
          ),
          decoration: BoxDecoration(
            gradient: AppGradients.gloss(widget.color),
            shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.circle
                ? null
                : BorderRadius.circular(widget.radius),
            border: Border.all(
              color: AppColors.foreground,
              width: widget.borderWidth,
            ),
            boxShadow: AppShadow.hard(shadow),
          ),
          child: CustomPaint(
            // the shiny highlight along the top edge
            foregroundPainter: _GlossPainter(
              circle: widget.circle,
              radius: widget.radius,
            ),
            child: Padding(
              padding: widget.circle ? EdgeInsets.zero : widget.padding,
              child: Center(
                widthFactor: widget.circle ? null : 1,
                heightFactor: widget.circle ? null : 1,
                child: ExcludeSemantics(child: widget.child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws a soft white shine just inside the top edge of a toy part.
class _GlossPainter extends CustomPainter {
  const _GlossPainter({required this.circle, required this.radius});
  final bool circle;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x66FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    if (circle) {
      final r = size.width / 2 - 9;
      canvas.drawArc(
        Rect.fromCircle(center: size.center(Offset.zero), radius: r),
        -2.5,
        0.9,
        false,
        paint,
      );
    } else {
      final inset = (radius.clamp(10.0, 40.0)) * 0.75;
      if (size.width > inset * 2 + 6) {
        canvas.drawLine(Offset(inset, 7), Offset(size.width - inset, 7), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GlossPainter old) =>
      old.circle != circle || old.radius != radius;
}
