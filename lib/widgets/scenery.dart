import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../services/settings.dart';
import 'fx.dart';
import '../theme/app_theme.dart';

/// How much scenery to draw.
enum SceneKind {
  full, // golden sky, clouds, hills, trees, fireflies (home, results)
  soft, // quiet sky and low hills (content screens, so text stays easy to read)
  night, // dark forest for the desktop background
}

/// The painted forest behind every screen. The still parts (sky, hills,
/// trees) are painted once and kept as a cached layer. Only the clouds and
/// fireflies move, on their own small layer, at about 25 frames a second.
/// They stand still when "reduce motion" is on, and the fireflies and the
/// cloud drift are dropped in "light effects" mode (slow computers).
class SceneBackground extends StatefulWidget {
  const SceneBackground({super.key, this.kind = SceneKind.soft});
  final SceneKind kind;

  @override
  State<SceneBackground> createState() => _SceneBackgroundState();
}

class _SceneBackgroundState extends State<SceneBackground> {
  final _clock = AmbientClock(const Duration(seconds: 120)); // 0..1 over 120 s

  @override
  void initState() {
    super.initState();
    AppSettings.lightPref.addListener(_sync);
    AppSettings.lightAuto.addListener(_sync);
    AppSettings.reduceMotionPref.addListener(_sync);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  /// Runs the little timer only while it is needed: motion allowed, screen
  /// visible, and the scene has something that moves.
  void _sync() {
    final move =
        !reduceMotion(context) &&
        !lightEffects() &&
        TickerMode.valuesOf(context).enabled &&
        widget.kind != SceneKind.soft;
    if (move) {
      _clock.start();
    } else {
      _clock.stop();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppSettings.lightPref.removeListener(_sync);
    AppSettings.lightAuto.removeListener(_sync);
    AppSettings.reduceMotionPref.removeListener(_sync);
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final light = lightEffects();
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _StillScenePainter(kind),
          ),
        ),
        if (kind != SceneKind.soft)
          RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _MovingScenePainter(_clock, kind, light),
            ),
          ),
      ],
    );
  }
}

/// Sky, glow, hills and trees. Never animates, so it is drawn once.
class _StillScenePainter extends CustomPainter {
  _StillScenePainter(this.kind);
  final SceneKind kind;

  bool get night => kind == SceneKind.night;
  bool get full => kind != SceneKind.soft;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;

    // ---- sky ----
    canvas.drawRect(
      rect,
      Paint()
        ..shader = (night ? AppGradients.forest : AppGradients.sky)
            .createShader(rect),
    );

    // ---- sun / moon glow ----
    final glowCenter = Offset(w * 0.82, h * (night ? 0.12 : 0.1));
    canvas.drawCircle(
      glowCenter,
      w * (night ? 0.35 : 0.55),
      Paint()
        ..shader = RadialGradient(
          colors: [
            (night ? const Color(0xFFBFE9C9) : AppColors.sun).withValues(
              alpha: night ? 0.28 : (full ? 0.55 : 0.3),
            ),
            (night ? const Color(0xFFBFE9C9) : AppColors.sun).withValues(
              alpha: 0,
            ),
          ],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: w * 0.55)),
    );

    // ---- hills (far, middle, near) ----
    final base = full ? 1.0 : 0.55;
    _hill(
      canvas,
      size,
      0.70,
      0.07,
      0.9,
      night ? const Color(0xFF1B4D40) : AppColors.hillFar,
      base,
    );
    _hill(
      canvas,
      size,
      0.80,
      0.06,
      1.7,
      night ? const Color(0xFF17443A) : AppColors.hillMid,
      base,
    );
    _hill(
      canvas,
      size,
      0.90,
      0.05,
      2.6,
      night ? const Color(0xFF123A33) : AppColors.hillNear,
      base,
    );

    // ---- trees along the hills ----
    if (full) {
      final treeColor = night ? const Color(0xFF0F2F2A) : AppColors.leafDark;
      for (var i = 0; i < 7; i++) {
        final x = w * ((i * 0.173 + 0.05) % 1.0);
        final y = h * (0.83 + (i % 3) * 0.03);
        _tree(
          canvas,
          Offset(x, y),
          (w / 430).clamp(0.8, 1.6) * (0.9 + (i % 3) * 0.2),
          treeColor,
        );
      }
    }
  }

  void _hill(
    Canvas canvas,
    Size size,
    double top,
    double amp,
    double phase,
    Color color,
    double alpha,
  ) {
    final path = Path()..moveTo(0, size.height);
    const steps = 24;
    for (var i = 0; i <= steps; i++) {
      final x = size.width * i / steps;
      final y =
          size.height *
          (top + amp * math.sin(i / steps * math.pi * 2 + phase) * 0.8);
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: alpha));
  }

  void _tree(Canvas canvas, Offset base, double s, Color leaf) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale(s);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-4, -26, 8, 28),
        const Radius.circular(3),
      ),
      Paint()..color = night ? const Color(0xFF0B2420) : AppColors.trunk,
    );
    final p = Paint()..color = leaf;
    canvas.drawCircle(const Offset(0, -46), 22, p);
    canvas.drawCircle(const Offset(-16, -32), 16, p);
    canvas.drawCircle(const Offset(16, -32), 16, p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StillScenePainter old) => old.kind != kind;
}

/// Clouds and fireflies: the only parts that move.
class _MovingScenePainter extends CustomPainter {
  _MovingScenePainter(this.anim, this.kind, this.light) : super(repaint: anim);
  final ValueListenable<double> anim;
  final SceneKind kind;
  final bool light;

  bool get night => kind == SceneKind.night;

  // Firefly spots are worked out once (same spots every time).
  static final List<(double, double, double)> _spots = () {
    final r = math.Random(7);
    return [
      for (var i = 0; i < 12; i++)
        (r.nextDouble(), r.nextDouble(), r.nextDouble() * math.pi * 2),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final t = anim.value; // 0..1 over 120 s

    // ---- clouds (drifting right, wrapping around) ----
    if (!night) {
      const clouds = [
        (0.12, 0.10, 1.0, 1.0),
        (0.62, 0.20, 0.75, 1.6),
        (0.35, 0.33, 0.6, 2.2),
      ];
      for (final (x, y, s, speed) in clouds) {
        final span = w + 220;
        final cx = ((x * w + t * span * 6 * speed) % span) - 110;
        _cloud(canvas, Offset(cx, h * y), s * (w / 430).clamp(0.8, 1.4));
      }
    }

    // ---- fireflies / sparkles ----
    if (light) return;
    final count = night ? 12 : 8;
    final glow = Paint();
    final core = Paint();
    for (var i = 0; i < count; i++) {
      final (rx, ry, ph) = _spots[i];
      final x = rx * w + math.sin(t * 2 * math.pi * 6 + ph) * 14;
      final y = h * (0.25 + ry * 0.6) + math.cos(t * 2 * math.pi * 9 + ph) * 10;
      final tw = 0.5 + 0.5 * math.sin(t * 2 * math.pi * 40 + ph);
      final p = Offset(x, y);
      glow.color = AppColors.sun.withValues(alpha: 0.18 * tw);
      canvas.drawCircle(p, 9, glow);
      core.color = const Color(0xFFFFF3B0).withValues(alpha: 0.35 + 0.6 * tw);
      canvas.drawCircle(p, 2.6, core);
    }
  }

  void _cloud(Canvas canvas, Offset c, double s) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-48, -4, 96, 26),
        const Radius.circular(13),
      ),
      p,
    );
    canvas.drawCircle(const Offset(-18, -4), 20, p);
    canvas.drawCircle(const Offset(10, -12), 26, p);
    canvas.drawCircle(const Offset(34, 2), 16, p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MovingScenePainter old) =>
      old.kind != kind || old.light != light;
}
