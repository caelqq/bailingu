import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'toy_surface.dart';

/// A speech bubble with a little tail pointing left (toward the tarsier).
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({
    super.key,
    required this.child,
    this.color = AppColors.card,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.minHeight = 0,
  });
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final tint = Color.lerp(color, Colors.white, 0.16)!;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ToySurface(
          color: color,
          radius: AppRadius.lg,
          depth: AppShadow.small,
          padding: padding,
          constraints: BoxConstraints(minHeight: minHeight),
          child: Align(alignment: Alignment.centerLeft, child: child),
        ),
        // the tail: a square turned 45 degrees, only two borders drawn
        Positioned(
          left: -11,
          top: 0,
          bottom: AppShadow.small,
          child: Center(
            child: Transform.rotate(
              angle: 0.785398,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: tint,
                  border: const Border(
                    left: BorderSide(
                      color: AppColors.foreground,
                      width: AppBorder.normal,
                    ),
                    bottom: BorderSide(
                      color: AppColors.foreground,
                      width: AppBorder.normal,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
