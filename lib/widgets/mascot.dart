import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// How the tarsier feels. There is only one picture, so moods are shown
/// with movement only.
enum MascotMood {
  idle, // gently breathing
  happy, // bounces up and down
  thinking, // tilts side to side slowly
  sleepy, // slow, small breathing
}

/// The tarsier mascot (assets/mascot.png).
class Mascot extends StatefulWidget {
  const Mascot({
    super.key,
    this.width = 90,
    this.height = 92,
    this.mood = MascotMood.idle,
  });
  final double width;
  final double height;
  final MascotMood mood;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);

  Duration get _period => switch (widget.mood) {
    MascotMood.idle => const Duration(milliseconds: 2400),
    MascotMood.happy => const Duration(milliseconds: 700),
    MascotMood.thinking => const Duration(milliseconds: 1800),
    MascotMood.sleepy => const Duration(milliseconds: 3600),
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Mascot old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) _sync();
  }

  /// Start (or stop) the looping animation. Stops when the phone asks for
  /// reduced motion.
  void _sync() {
    if (MediaQuery.of(context).disableAnimations) {
      _c.stop();
      _c.value = 0;
      return;
    }
    _c.duration = _period;
    if (!_c.isAnimating) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      'assets/mascot.png',
      width: widget.width,
      height: widget.height,
      fit: BoxFit.contain,
      semanticLabel: 'Tarsier, ang higala sa Basahay',
      // If the picture is ever missing we show a friendly circle, never a crash.
      errorBuilder: (context, error, stack) => SizedBox(
        width: widget.width,
        height: widget.height,
        child: const Icon(Icons.pets, size: 48, color: AppColors.muted),
      ),
    );
    return AnimatedBuilder(
      animation: _c,
      child: image,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_c.value);
        switch (widget.mood) {
          case MascotMood.idle:
            return Transform.scale(
              scale: 1 + 0.03 * t,
              alignment: Alignment.bottomCenter,
              child: child,
            );
          case MascotMood.happy:
            return Transform.translate(
              offset: Offset(0, -widget.height * 0.1 * t),
              child: child,
            );
          case MascotMood.thinking:
            return Transform.rotate(
              angle: (t - 0.5) * 2 * (math.pi / 36),
              child: child,
            );
          case MascotMood.sleepy:
            return Transform.scale(
              scale: 1 + 0.015 * t,
              alignment: Alignment.bottomCenter,
              child: Transform.rotate(angle: 0.06, child: child),
            );
        }
      },
    );
  }
}

/// The Basahay logo (assets/basahay_logo.png).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/basahay_logo.png',
      width: size,
      height: size,
      semanticLabel: 'Basahay',
      errorBuilder: (context, error, stack) => SizedBox(
        width: size,
        height: size,
        child: Center(child: Text('B', style: display(size * 0.6))),
      ),
    );
  }
}
