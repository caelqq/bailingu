import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../services/settings.dart';
import '../theme/app_theme.dart';

/// Fades and slides a child up when it first appears. Give each item in a
/// list its own [index] so they arrive one after another (staggered).
class Entrance extends StatelessWidget {
  const Entrance({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final delay = AppMotion.stagger * math.min(index, 9);
    final total = AppMotion.entrance + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (context, t, child) {
        final local =
            ((t * total.inMilliseconds - delay.inMilliseconds) /
                    AppMotion.entrance.inMilliseconds)
                .clamp(0.0, 1.0);
        final eased = Curves.easeOutCubic.transform(local);
        return Opacity(
          opacity: eased,
          child: Transform.translate(
            offset: Offset(0, (1 - eased) * 26),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Pops a child in with a springy scale after [delay].
class PopIn extends StatelessWidget {
  const PopIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 450),
  });
  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final total = duration + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (context, t, child) {
        final local =
            ((t * total.inMilliseconds - delay.inMilliseconds) /
                    duration.inMilliseconds)
                .clamp(0.0, 1.0);
        final scale = Curves.elasticOut.transform(local);
        return Opacity(
          opacity: local > 0 ? 1 : 0,
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: child,
    );
  }
}

/// Wobbles sideways each time [shakes] goes up (a gentle "not quite").
class Shake extends StatefulWidget {
  const Shake({super.key, required this.shakes, required this.child});
  final int shakes;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (widget.shakes != old.shakes && !reduceMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = _c.value;
        final dx = math.sin(t * math.pi * 6) * 9 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}

/// A gentle pulsing glow/scale (used for the hint).
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child, this.active = true});
  final Widget child;
  final bool active;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> {
  // One full swell and shrink every 1.4 s, on the shared ambient clock.
  final _c = AmbientClock(const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Pulse old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.active && !reduceMotion(context)) {
      if (TickerMode.valuesOf(context).enabled) {
        _c.start();
      } else {
        _c.stop();
      }
    } else {
      _c.reset();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final tri = 1 - (2 * _c.value - 1).abs(); // 0..1..0
        return Transform.scale(scale: 1 + 0.06 * tri, child: child);
      },
    );
  }
}

/// A little burst of stars and dots around the center. Plays every time
/// [burst] goes up. Put it in a Stack, over the thing that should sparkle.
class SparkleBurst extends StatefulWidget {
  const SparkleBurst({super.key, required this.burst, this.radius = 70});
  final int burst;
  final double radius;

  @override
  State<SparkleBurst> createState() => _SparkleBurstState();
}

class _SparkleBurstState extends State<SparkleBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void didUpdateWidget(SparkleBurst old) {
    super.didUpdateWidget(old);
    if (widget.burst != old.burst && !reduceMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _SparklePainter(_c.value, widget.radius, _c.isAnimating),
        ),
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.t, this.radius, this.on);
  final double t;
  final double radius;
  final bool on;

  @override
  void paint(Canvas canvas, Size size) {
    if (!on || t <= 0 || t >= 1) return;
    final c = size.center(Offset.zero);
    final out = Curves.easeOutCubic.transform(t);
    const colors = [
      AppColors.yellow,
      AppColors.primary,
      AppColors.teal,
      AppColors.pink,
    ];
    for (var i = 0; i < 12; i++) {
      final a = i / 12 * math.pi * 2 + 0.3;
      final d = radius * (0.35 + 0.65 * out) * (i.isEven ? 1 : 0.7);
      final p = c + Offset(math.cos(a), math.sin(a)) * d;
      final paint = Paint()
        ..color = colors[i % 4].withValues(alpha: (1 - t).clamp(0, 1));
      final r = (i.isEven ? 7.0 : 4.5) * (1 - t * 0.5);
      if (i % 3 == 0) {
        _star(canvas, p, r * 1.6, paint);
      } else {
        canvas.drawCircle(p, r, paint);
      }
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final rr = i.isEven ? r : r * 0.4;
      final a = i / 8 * math.pi * 2 - math.pi / 2;
      final p = c + Offset(math.cos(a), math.sin(a)) * rr;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), paint);
  }

  @override
  bool shouldRepaint(covariant _SparklePainter old) => old.t != t;
}

/// A slow looping clock for ambient (always-on, decorative) animation.
///
/// All clocks share ONE timer that ticks about 30 times a second, so every
/// ambient animation on screen (scenery, tarsier, floating landmarks) is
/// drawn in the same frame. Gentle motion looks the same, but the computer
/// draws far fewer frames than with a separate animation per widget.
/// Call [start] / [stop] as the screen becomes visible or hidden; when no
/// clock is running, no timer runs and nothing is redrawn.
class AmbientClock extends ChangeNotifier implements ValueListenable<double> {
  AmbientClock(this.period);
  final Duration period;

  static const _step = Duration(milliseconds: 33);
  static final Stopwatch _watch = Stopwatch()..start();
  static final Set<AmbientClock> _running = {};
  static Timer? _timer;

  double _value = 0;

  /// Where we are in the loop, 0..1.
  @override
  double get value => _value;

  bool get running => _running.contains(this);

  void start() {
    if (!_running.add(this)) return;
    _timer ??= Timer.periodic(_step, (_) {
      final now = _watch.elapsedMicroseconds;
      for (final c in _running.toList()) {
        c._value = (now % c.period.inMicroseconds) / c.period.inMicroseconds;
        c.notifyListeners();
      }
    });
  }

  void stop() {
    _running.remove(this);
    if (_running.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }

  /// Back to the start of the loop (used when motion is switched off).
  void reset() {
    stop();
    _value = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
