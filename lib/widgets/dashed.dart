import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// ============================================================
// DASHED LINES / BORDERS
// ============================================================
class DashedPainter extends CustomPainter {
  DashedPainter({
    this.radius = 0,
    this.line = false,
    this.strokeWidth = 3,
    this.dash = 9,
    this.gap = 6,
  });
  final double radius;
  final bool line; // true = a straight line, false = a rounded box border
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (line) {
      path.moveTo(0, size.height / 2);
      path.lineTo(size.width, size.height / 2);
    } else {
      final half = strokeWidth / 2;
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            half,
            half,
            size.width - strokeWidth,
            size.height - strokeWidth,
          ),
          Radius.circular(radius),
        ),
      );
    }
    final paint = Paint()
      ..color = AppColors.foreground
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A straight dashed line (3px tall) that fills the available width.
class DashedLine extends StatelessWidget {
  const DashedLine({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 3,
      width: double.infinity,
      child: CustomPaint(painter: DashedPainter(line: true)),
    );
  }
}
