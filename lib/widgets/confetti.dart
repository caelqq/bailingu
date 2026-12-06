import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/settings.dart';
import '../theme/app_theme.dart';

/// Colored paper that rains down for a couple of seconds (celebrations).
class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // No falling paper for people who asked for less motion.
    if (reduceMotion(context)) return const SizedBox.shrink();
    return RepaintBoundary(
      child: CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_c)),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.anim) : super(repaint: anim);
  final Animation<double> anim;

  static const _colors = [
    AppColors.yellow,
    AppColors.teal,
    AppColors.primary,
    AppColors.pink,
    AppColors.accent,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final secs = anim.value * 3.2;
    final r = math.Random(3);
    for (var i = 0; i < 46; i++) {
      final x0 = r.nextDouble() * size.width;
      final delay = r.nextDouble() * 0.6;
      final speed = 0.75 + r.nextDouble() * 0.5;
      final sway = 14 + r.nextDouble() * 22;
      final spin = 3 + r.nextDouble() * 6;
      final kind = i % 3;
      final t = ((secs - delay) / (2.4 / speed)).clamp(0.0, 1.0);
      if (t <= 0 || t >= 1) continue;
      // burst up a little first, then fall
      final y = -30 + size.height * 0.9 * Curves.easeIn.transform(t);
      final x = x0 + math.sin(t * math.pi * 3 + i) * sway;
      final paint = Paint()
        ..color = _colors[i % _colors.length].withValues(
          alpha: (1 - t * t * t).clamp(0, 1),
        );
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * spin);
      switch (kind) {
        case 0:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-5, -8, 10, 16),
              const Radius.circular(2),
            ),
            paint,
          );
        case 1:
          canvas.drawCircle(Offset.zero, 5, paint);
        default:
          final star = Path();
          for (var k = 0; k < 10; k++) {
            final rad = k.isEven ? 9.0 : 4.0;
            final a = k / 10 * math.pi * 2 - math.pi / 2;
            final p = Offset(math.cos(a), math.sin(a)) * rad;
            k == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
          }
          canvas.drawPath(star..close(), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => false;
}
