import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// ============================================================
// CONFETTI  (shown when a word is finished)
// ============================================================
class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // No falling paper for people who asked for less motion.
    if (MediaQuery.of(context).disableAnimations) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        return AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final secs = _c.value * 2.8;
            return Stack(
              children: [
                for (var i = 0; i < 21; i++)
                  _piece(i, secs, box.maxWidth, box.maxHeight),
              ],
            );
          },
        );
      },
    );
  }

  Widget _piece(int i, double secs, double width, double height) {
    final t = ((secs - i * 0.035) / 2.0).clamp(0.0, 1.0).toDouble();
    final color = i % 3 == 0 ? AppColors.teal : (i % 3 == 1 ? AppColors.yellow : AppColors.primary);
    return Positioned(
      left: width * (i * 4.7 / 100),
      top: 120 + t * (height - 260).clamp(100.0, 2000.0),
      child: Opacity(
        opacity: (1 - t * t).clamp(0.0, 1.0).toDouble(),
        child: Transform.rotate(
          angle: 0.44 + t * 5.5,
          child: Container(width: 9, height: 15, color: color),
        ),
      ),
    );
  }
}
