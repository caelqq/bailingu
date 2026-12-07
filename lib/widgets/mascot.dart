import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/settings.dart';
import '../theme/app_theme.dart';
import 'fx.dart';

/// How the tarsier feels. Each mood is shown with movement and face changes.
enum MascotMood {
  idle, // breathing, blinking, looking around
  happy, // bouncing, big smile
  cheer, // jumping with an open mouth (celebration)
  thinking, // looks up and tilts
  sleepy, // heavy eyelids, slow breathing
}

/// The tarsier mascot, drawn in code so it can blink, look around, wiggle its
/// ears and change its face. (The PNG is still used for the app icon.)
class Mascot extends StatefulWidget {
  const Mascot({
    super.key,
    this.width = 90,
    this.height,
    this.mood = MascotMood.idle,
    this.shadow = false,
  });
  final double width;

  /// Ignored: the height always follows the picture's shape (864 x 680).
  final double? height;
  final MascotMood mood;

  /// A soft shadow on the ground under the tarsier.
  final bool shadow;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> {
  // 8.4 seconds is a multiple of every rhythm below, so the loop never jumps.
  static const _loop = 8.4;
  late final AmbientClock _c = AmbientClock(const Duration(milliseconds: 8400));
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = reduceMotion(context);
    if (_still) {
      _c.reset();
    } else if (TickerMode.valuesOf(context).enabled) {
      _c.start(); // runs only while the screen is showing
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.width * 680 / 864;
    return Semantics(
      label: 'Tarsier, ang higala sa Bailingu',
      image: true,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value * _loop;
              final f = _frame(t, widget.mood, _still);
              return SizedBox(
                width: widget.width,
                height: h,
                child: CustomPaint(
                  painter: _TarsierPainter(f, widget.shadow),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Work out how the face and body look at time [t] (in seconds).
  static _Frame _frame(double t, MascotMood mood, bool still) {
    if (still) {
      return _Frame(
        mouth: mood == MascotMood.happy || mood == MascotMood.cheer ? 1 : 0,
        lid: mood == MascotMood.sleepy ? 0.45 : 0,
      );
    }
    double tri(double x) => 1 - (2 * x - 1).abs(); // 0..1..0
    // Blink for ~0.18 s every 2.8 s.
    final bp = (t % 2.8) / 2.8;
    var blink = bp < 0.064 ? tri(bp / 0.064) : 0.0;
    // Ear wiggle once per loop.
    final ew = t > 5.0 && t < 5.6 ? math.sin((t - 5.0) / 0.6 * math.pi * 4) : 0.0;
    final breathe = math.sin(t / 4.2 * 2 * math.pi);
    switch (mood) {
      case MascotMood.idle:
        return _Frame(
          lid: blink,
          lookX: 0.7 * math.sin(t / 4.2 * 2 * math.pi),
          lookY: 0.15 * math.sin(t / 2.1 * 2 * math.pi),
          ear: ew * 0.12,
          scaleY: 1 + 0.018 * breathe,
        );
      case MascotMood.happy:
        final b = (math.sin(t / 0.7 * 2 * math.pi)).abs();
        return _Frame(
          lid: blink,
          mouth: 1,
          lift: b * 0.09,
          ear: math.sin(t / 0.7 * 2 * math.pi) * 0.07,
          lookX: 0,
        );
      case MascotMood.cheer:
        final b = (math.sin(t / 0.7 * 2 * math.pi)).abs();
        return _Frame(
          mouth: 2,
          lift: b * 0.12,
          tilt: math.sin(t / 1.4 * 2 * math.pi) * 0.12,
          ear: math.sin(t / 0.35 * 2 * math.pi) * 0.18,
          squint: 1,
        );
      case MascotMood.thinking:
        blink = blink * 0.8;
        return _Frame(
          lid: blink,
          lookX: 0.7,
          lookY: -0.8,
          tilt: 0.1 * math.sin(t / 2.8 * 2 * math.pi),
          mouth: -1,
          ear: ew * 0.1,
        );
      case MascotMood.sleepy:
        return _Frame(
          lid: 0.5 + 0.25 * (0.5 + 0.5 * math.sin(t / 4.2 * 2 * math.pi)),
          tilt: 0.07,
          scaleY: 1 + 0.012 * breathe,
          lookY: 0.4,
        );
    }
  }
}

class _Frame {
  const _Frame({
    this.lid = 0,
    this.lookX = 0,
    this.lookY = 0,
    this.ear = 0,
    this.mouth = 0,
    this.lift = 0,
    this.tilt = 0,
    this.scaleY = 1,
    this.squint = 0,
  });
  final double lid; // 0 open .. 1 closed
  final double lookX; // -1..1
  final double lookY; // -1..1
  final double ear; // ear rotation (radians)
  final double mouth; // -1 thinking, 0 smile, 1 happy, 2 wide open
  final double lift; // jump height (fraction of the picture height)
  final double tilt; // whole body rotation
  final double scaleY;
  final double squint; // happy eyes (lower lid raised)
}

class _TarsierPainter extends CustomPainter {
  _TarsierPainter(this.f, this.shadow);
  final _Frame f;
  final bool shadow;

  static const _navy = AppColors.foreground;
  static const _orange = AppColors.primary;
  static const _pink = AppColors.pink;

  @override
  void paint(Canvas canvas, Size size) {
    // Everything is drawn on an 864 x 680 canvas, then scaled to fit.
    final s = size.width / 864;
    canvas.save();
    canvas.scale(s, s);

    if (shadow) {
      canvas.drawOval(
        const Rect.fromLTWH(170, 612, 524, 60),
        Paint()..color = const Color(0x221C274D),
      );
    }

    // Move/rotate the whole tarsier (jump, tilt, breathing).
    canvas.translate(432, 640);
    canvas.translate(0, -f.lift * 680);
    canvas.rotate(f.tilt);
    canvas.scale(1, f.scaleY);
    canvas.translate(-432, -640);

    final stroke = Paint()
      ..color = _navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // ---- ears ----
    void ear(Offset c, double dir) {
      canvas.save();
      canvas.translate(c.dx + dir * 40, c.dy + 120); // pivot near the head
      canvas.rotate(f.ear * dir);
      canvas.translate(-(c.dx + dir * 40), -(c.dy + 120));
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(dir * 0.32);
      final outer = Rect.fromCenter(
        center: Offset.zero,
        width: 190,
        height: 240,
      );
      canvas.drawOval(outer, Paint()..color = _orange);
      canvas.drawOval(outer, stroke);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 14), width: 100, height: 156),
        Paint()..color = _pink,
      );
      canvas.restore();
      canvas.restore();
    }

    ear(const Offset(183, 150), -1);
    ear(const Offset(681, 150), 1);

    // ---- head (with a soft light on the top-left) ----
    final head = Rect.fromCenter(
      center: const Offset(432, 375),
      width: 584,
      height: 496,
    );
    canvas.drawOval(
      head,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.55),
          radius: 1.0,
          colors: [Color(0xFFFFA463), _orange],
        ).createShader(head),
    );
    canvas.drawOval(head, stroke);

    // tuft on top
    final tuft = Path()
      ..moveTo(396, 130)
      ..quadraticBezierTo(404, 96, 430, 112)
      ..quadraticBezierTo(458, 92, 470, 130);
    canvas.drawPath(tuft, stroke..strokeWidth = 18);
    stroke.strokeWidth = 22;

    // ---- eyes ----
    void eye(Offset c) {
      final white = Paint()..color = Colors.white;
      canvas.drawCircle(c, 102, white);
      // pupil follows where the tarsier looks
      final pc = c + Offset(f.lookX * 16, f.lookY * 14 + 10);
      canvas.drawCircle(pc, 66, Paint()..color = _navy);
      canvas.drawCircle(
        pc + const Offset(24, -30),
        22,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        pc + const Offset(-16, 38),
        10,
        Paint()..color = Colors.white,
      );
      // eyelids (blink / sleepy): orange skin sliding down over the eye
      if (f.lid > 0.01 || f.squint > 0) {
        canvas.save();
        canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: 100)));
        if (f.lid > 0.01) {
          final bottom = c.dy - 102 + 204 * f.lid;
          canvas.drawRect(
            Rect.fromLTRB(c.dx - 110, c.dy - 120, c.dx + 110, bottom),
            Paint()..color = _orange,
          );
          canvas.drawLine(
            Offset(c.dx - 100, bottom),
            Offset(c.dx + 100, bottom),
            Paint()
              ..color = _navy
              ..strokeWidth = 14,
          );
        }
        if (f.squint > 0) {
          // happy eyes: cheeks push the lower lid up
          final top = c.dy + 30;
          final lower = Path()
            ..moveTo(c.dx - 110, c.dy + 120)
            ..lineTo(c.dx - 110, top + 30)
            ..quadraticBezierTo(c.dx, top - 36, c.dx + 110, top + 30)
            ..lineTo(c.dx + 110, c.dy + 120)
            ..close();
          canvas.drawPath(lower, Paint()..color = _orange);
          canvas.drawPath(
            Path()
              ..moveTo(c.dx - 100, top + 28)
              ..quadraticBezierTo(c.dx, top - 34, c.dx + 100, top + 28),
            Paint()
              ..color = _navy
              ..style = PaintingStyle.stroke
              ..strokeWidth = 14,
          );
        }
        canvas.restore();
      }
      canvas.drawCircle(c, 102, stroke..strokeWidth = 20);
      stroke.strokeWidth = 22;
    }

    eye(const Offset(312, 352));
    eye(const Offset(553, 352));

    // ---- cheeks, nose ----
    final cheek = Paint()..color = _pink;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(222, 486), width: 90, height: 58),
      cheek,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(642, 486), width: 90, height: 58),
      cheek,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(432, 487), width: 54, height: 36),
      Paint()..color = _navy,
    );

    // ---- mouth ----
    if (f.mouth >= 1) {
      final open = f.mouth == 2 ? 1.0 : 0.6;
      final m = Path()
        ..moveTo(372, 522)
        ..quadraticBezierTo(432, 530, 492, 522)
        ..quadraticBezierTo(480, 522 + 78 * open, 432, 522 + 78 * open)
        ..quadraticBezierTo(384, 522 + 78 * open, 372, 522)
        ..close();
      canvas.drawPath(m, Paint()..color = _navy);
      canvas.save();
      canvas.clipPath(m);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(432, 522 + 78 * open),
          width: 70,
          height: 40,
        ),
        Paint()..color = _pink,
      );
      canvas.restore();
      canvas.drawPath(m, stroke..strokeWidth = 16);
      stroke.strokeWidth = 22;
    } else if (f.mouth < 0) {
      // "hmm" mouth
      canvas.drawPath(
        Path()
          ..moveTo(402, 540)
          ..quadraticBezierTo(440, 528, 470, 538),
        stroke..strokeWidth = 18,
      );
      stroke.strokeWidth = 22;
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(382, 528)
          ..quadraticBezierTo(432, 574, 482, 528),
        stroke..strokeWidth = 20,
      );
      stroke.strokeWidth = 22;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TarsierPainter old) =>
      old.f.lid != f.lid ||
      old.f.lookX != f.lookX ||
      old.f.lookY != f.lookY ||
      old.f.ear != f.ear ||
      old.f.lift != f.lift ||
      old.f.tilt != f.tilt ||
      old.f.scaleY != f.scaleY ||
      old.f.mouth != f.mouth ||
      old.f.squint != f.squint ||
      old.shadow != shadow;
}

/// The Bailingu logo (assets/basahay_logo.png).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) {
    // Decode at the size shown (the file is 1024 px; 46 px needs far less).
    final px = (size * MediaQuery.devicePixelRatioOf(context)).ceil();
    return Image.asset(
      'assets/basahay_logo.png',
      width: size,
      height: size,
      cacheWidth: px,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Bailingu',
      errorBuilder: (context, error, stack) => SizedBox(
        width: size,
        height: size,
        child: Center(child: Text('B', style: display(size * 0.6))),
      ),
    );
  }
}
