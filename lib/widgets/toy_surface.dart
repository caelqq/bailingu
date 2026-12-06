import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Anything with the toy outline: navy border + hard shadow.
/// Use this instead of writing BoxDecoration by hand.
class ToySurface extends StatelessWidget {
  const ToySurface({
    super.key,
    required this.child,
    this.color = AppColors.card,
    this.radius = AppRadius.xl,
    this.padding = EdgeInsets.zero,
    this.depth = AppShadow.normal,
    this.borderWidth = AppBorder.normal,
    this.constraints,
    this.glossy = true,
  });
  final Widget child;
  final Color color;
  final double radius;
  final EdgeInsets padding;
  final double depth;
  final double borderWidth;
  final BoxConstraints? constraints;

  /// Soft top light on the surface (set false for flat panels).
  final bool glossy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      constraints: constraints,
      decoration: BoxDecoration(
        color: glossy ? null : color,
        gradient: glossy ? AppGradients.gloss(color) : null,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.foreground, width: borderWidth),
        boxShadow: depth > 0 ? AppShadow.hard(depth) : null,
      ),
      child: child,
    );
  }
}

/// A white card with a thick border and a hard shadow.
class ToyCard extends StatelessWidget {
  const ToyCard({
    super.key,
    required this.child,
    this.color = AppColors.card,
    this.radius = AppRadius.xl,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final Color color;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ToySurface(
      color: color,
      radius: radius,
      padding: padding,
      child: child,
    );
  }
}

/// A soft rounded panel with no border (used for banners and picture frames).
class SoftPanel extends StatelessWidget {
  const SoftPanel({
    super.key,
    required this.child,
    this.color = AppColors.secondary,
    this.radius = AppRadius.xl,
    this.padding = EdgeInsets.zero,
    this.constraints,
  });
  final Widget child;
  final Color color;
  final double radius;
  final EdgeInsets padding;
  final BoxConstraints? constraints;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      constraints: constraints,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
