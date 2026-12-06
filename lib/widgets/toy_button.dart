import 'package:flutter/material.dart';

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
        onTap: widget.onTap,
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
          padding: widget.circle ? EdgeInsets.zero : widget.padding,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.color,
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
          child: ExcludeSemantics(child: widget.child),
        ),
      ),
    );
  }
}
