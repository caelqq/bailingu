import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/word.dart';
import '../services/app_state.dart';
import '../services/settings.dart';
import '../strings.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

// ============================================================
// HOME SCREEN  ("Atong ka-agi")
// A storybook forest with a winding path. Each stop on the path is a
// landmark. The tarsier sits at the current stop and hops to the one you tap.
// ============================================================

enum _StopState { open, soon, locked }

class _Stop {
  const _Stop(this.kind, this.label, this.x, this.y, this.state, this.route);
  final LandmarkKind kind;
  final String label;
  final double x; // position on the map, as a fraction of the width
  final double y; // ... and of the height
  final _StopState state;
  final String? route;
}

// From the bottom of the map (start) to the top (end).
const _stops = [
  _Stop(LandmarkKind.letra, 'Letra', 0.27, 0.80, _StopState.soon, null),
  _Stop(LandmarkKind.silaba, 'Silaba', 0.73, 0.635, _StopState.soon, null),
  _Stop(LandmarkKind.dula, 'Dula', 0.27, 0.465, _StopState.open, '/games'),
  _Stop(LandmarkKind.pulong, 'Pulong', 0.73, 0.30, _StopState.open, '/words'),
  // REVIEW: low: 'Sentence' is English
  _Stop(LandmarkKind.sentence, 'Sentence', 0.3, 0.115, _StopState.locked, null),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        // Fills the frame above the floating menu. The map takes the leftover
        // height and scales to it, so no stop is cut off and nothing scrolls.
        return FitBox(
          minHeight: 740,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSize.navClearance),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.screenX,
                    18,
                    AppSpace.screenX,
                    0,
                  ),
                  child: Entrance(index: 0, child: _header()),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.screenX,
                    AppSpace.lg,
                    AppSpace.screenX,
                    0,
                  ),
                  child: Entrance(
                    index: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Maayong adlaw!',
                          style: body(
                            AppText.small,
                            color: AppColors.muted,
                            weight: FontWeight.w800,
                          ),
                        ),
                        Semantics(
                          header: true,
                          child: Text(
                            'Atong ka-agi',
                            style: display(AppText.display, height: 1.05),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.screenX,
                    AppSpace.md,
                    AppSpace.screenX,
                    0,
                  ),
                  child: Entrance(
                    index: 2,
                    child: SegmentedPill(
                      labels: const ['Ang bata ra usa', 'Uban sa Ginikanan'],
                      icons: const [Icons.person_rounded, Icons.people_rounded],
                      selected: app.family ? 1 : 0,
                      onChanged: (i) => app.setFamily(i == 1),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                const Expanded(child: Entrance(index: 3, child: JourneyMap())),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _header() {
    return Row(
      children: [
        const BrandLogo(size: 46),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Bailingu',
                maxLines: 1,
                softWrap: false,
                style: display(AppText.title),
              ),
            ),
          ),
        ),
        if (app.streak > 0) ...[
          StreakPill(days: app.streak),
          const SizedBox(width: AppSpace.sm),
        ],
        StarPill(count: app.stars),
      ],
    );
  }
}

/// The illustrated path with the five landmarks and the tarsier.
class JourneyMap extends StatefulWidget {
  const JourneyMap({super.key});

  @override
  State<JourneyMap> createState() => _JourneyMapState();
}

class _JourneyMapState extends State<JourneyMap> with TickerProviderStateMixin {
  static const _mapHeight = 590.0;
  static const _art = 104.0;

  /// The slow up-and-down float of the landmarks.
  late final AmbientClock _float = AmbientClock(const Duration(seconds: 4));

  /// The tarsier's hop from one stop to the next.
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );

  int _at = 2; // the tarsier starts at "Dula"
  int _from = 2;
  bool _hopping = false;

  @override
  void initState() {
    super.initState();
    AppSettings.lightPref.addListener(_syncFloat);
    AppSettings.lightAuto.addListener(_syncFloat);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncFloat();
  }

  void _syncFloat() {
    if (reduceMotion(context) || lightEffects()) {
      _float.reset();
    } else if (TickerMode.valuesOf(context).enabled) {
      _float.start();
    } else {
      _float.stop();
    }
  }

  @override
  void dispose() {
    AppSettings.lightPref.removeListener(_syncFloat);
    AppSettings.lightAuto.removeListener(_syncFloat);
    _float.dispose();
    _hop.dispose();
    super.dispose();
  }

  Offset _anchor(int i, double w) {
    final s = _stops[i];
    final side = s.x < 0.5 ? 1.0 : -1.0; // tarsier sits beside the landmark
    return Offset(s.x * w + side * 84, s.y * _mapHeight + 30);
  }

  Future<void> _tap(int i) async {
    if (_hopping) return;
    final s = _stops[i];
    if (s.state == _StopState.locked) {
      showToySnack(context, S.stopLocked);
      return;
    }
    if (i != _at) {
      _from = _at;
      _at = i;
      setState(() => _hopping = true);
      if (reduceMotion(context)) {
        _hop.value = 1;
      } else {
        await _hop.forward(from: 0);
      }
      if (!mounted) return;
      setState(() => _hopping = false);
    }
    if (!mounted) return;
    if (s.state == _StopState.soon) {
      showToySnack(context, S.stopSoon);
    } else if (s.route != null) {
      goTo(context, s.route!);
    }
  }

  String? _badge(_Stop s) => switch (s.kind) {
    LandmarkKind.dula => '${app.stars}',
    LandmarkKind.pulong => '${app.unlockedCount}/${kWords.length}',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // The map is drawn at a fixed design size (width x 590) and scaled to
        // the height that is left, so all five stops always fit.
        final s = (box.maxHeight / _mapHeight).clamp(0.4, 1.3);
        final w = box.maxWidth / s;
        return FittedBox(
          child: SizedBox(
            width: w,
            height: _mapHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _PathPainter(w, _mapHeight)),
                ),
                for (var i = 0; i < _stops.length; i++) _landmark(i, w),
                _tarsier(w),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _landmark(int i, double w) {
    final s = _stops[i];
    final locked = s.state == _StopState.locked;
    final badge = _badge(s);
    return Positioned(
      left: s.x * w - 70,
      top: s.y * _mapHeight - 66,
      width: 140,
      child: AnimatedBuilder(
        animation: _float,
        builder: (context, child) => Transform.translate(
          offset: Offset(
            0,
            locked ? 0 : math.sin((_float.value + i * 0.2) * 2 * math.pi) * 3,
          ),
          child: child,
        ),
        child: RepaintBoundary(
          child: Semantics(
            button: true,
            label: locked
                ? '${s.label}, naka-lock'
                : s.state == _StopState.soon
                ? '${s.label}, hapit na'
                : s.label,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _tap(i),
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ColorFiltered(
                          colorFilter: locked
                              ? const ColorFilter.matrix([
                                  0.4,
                                  0.4,
                                  0.1,
                                  0,
                                  60,
                                  0.4,
                                  0.4,
                                  0.1,
                                  0,
                                  60,
                                  0.4,
                                  0.4,
                                  0.1,
                                  0,
                                  60,
                                  0,
                                  0,
                                  0,
                                  0.9,
                                  0,
                                ])
                              : const ColorFilter.mode(
                                  Colors.transparent,
                                  BlendMode.dst,
                                ),
                          child: LandmarkArt(kind: s.kind, size: _art),
                        ),
                        if (locked)
                          const Positioned(
                            right: -2,
                            top: 28,
                            child: _RoundBadge(
                              child: Icon(
                                Icons.lock_rounded,
                                size: 16,
                                color: AppColors.foreground,
                              ),
                            ),
                          ),
                        if (s.state == _StopState.soon)
                          const Positioned(
                            right: -2,
                            top: 28,
                            child: _RoundBadge(
                              child: Icon(
                                Icons.hourglass_top_rounded,
                                size: 16,
                                color: AppColors.foreground,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    ToySurface(
                      radius: AppRadius.md,
                      borderWidth: AppBorder.thin,
                      depth: AppShadow.tiny,
                      color: locked ? AppColors.secondary : AppColors.card,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.md,
                        vertical: 1,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              s.label,
                              maxLines: 1,
                              softWrap: false,
                              style: display(AppText.normal + 1),
                            ),
                            if (badge != null) ...[
                              const SizedBox(width: 6),
                              if (s.kind == LandmarkKind.dula)
                                const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: AppColors.foreground,
                                ),
                              Text(
                                badge,
                                style: display(
                                  AppText.small,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The tarsier: sits beside the current stop and hops along an arc.
  Widget _tarsier(double w) {
    const size = 84.0;
    return AnimatedBuilder(
      animation: _hop,
      builder: (context, _) {
        final a = _anchor(_from, w);
        final b = _anchor(_at, w);
        final t = _hopping ? Curves.easeInOut.transform(_hop.value) : 1.0;
        final p = Offset.lerp(a, b, t)!;
        final arc = _hopping ? math.sin(_hop.value * math.pi) * 54 : 0.0;
        return Positioned(
          left: p.dx - size / 2,
          top: p.dy - size * 0.4 - arc,
          child: IgnorePointer(
            child: Mascot(
              width: size,
              shadow: true,
              mood: _hopping ? MascotMood.happy : MascotMood.idle,
            ),
          ),
        );
      },
    );
  }
}

class _RoundBadge extends StatelessWidget {
  const _RoundBadge({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ToySurface(
      color: AppColors.yellow,
      radius: AppRadius.pill,
      borderWidth: AppBorder.thin,
      depth: 0,
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}

/// The winding golden path, bushes, flowers and trees along the way.
class _PathPainter extends CustomPainter {
  _PathPainter(this.w, this.h);
  final double w;
  final double h;

  /// A smooth curve through the given points (Catmull-Rom turned into Béziers).
  Path _smooth(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = i == 0 ? pts[i] : pts[i - 1];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = i + 2 < pts.length ? pts[i + 2] : p2;
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // ---- scenery along the path (drawn first, so the path sits on top) ----
    void tree(double x, double y, double s) {
      final c = Offset(x * w, y * h);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: c + Offset(0, 22 * s),
            width: 12 * s,
            height: 44 * s,
          ),
          Radius.circular(4 * s),
        ),
        Paint()..color = AppColors.trunk,
      );
      for (final o in [
        (0.0, -14.0, 30.0),
        (-20.0, 4.0, 22.0),
        (20.0, 4.0, 22.0),
      ]) {
        canvas.drawCircle(
          c + Offset(o.$1 * s, o.$2 * s),
          o.$3 * s,
          Paint()..color = AppColors.leafDark,
        );
      }
      canvas.drawCircle(
        c + Offset(-8 * s, -22 * s),
        9 * s,
        Paint()..color = const Color(0x40FFFFFF),
      );
    }

    void bush(double x, double y, double s) {
      final c = Offset(x * w, y * h);
      final p = Paint()..color = AppColors.hillNear;
      canvas.drawCircle(c + Offset(-12 * s, 0), 14 * s, p);
      canvas.drawCircle(c + Offset(10 * s, 2 * s), 16 * s, p);
      canvas.drawCircle(c + Offset(0, -8 * s), 15 * s, p);
    }

    void flower(double x, double y, Color color) {
      final c = Offset(x * w, y * h);
      for (var i = 0; i < 5; i++) {
        final a = i / 5 * math.pi * 2;
        canvas.drawCircle(
          c + Offset(math.cos(a), math.sin(a)) * 5,
          3.6,
          Paint()..color = color,
        );
      }
      canvas.drawCircle(c, 2.6, Paint()..color = AppColors.yellow);
    }

    tree(0.07, 0.2, 1.1);
    tree(0.93, 0.5, 1.0);
    tree(0.06, 0.66, 0.9);
    tree(0.95, 0.9, 1.1);
    bush(0.52, 0.2, 1);
    bush(0.1, 0.4, 0.9);
    bush(0.88, 0.78, 0.9);
    bush(0.5, 0.97, 1);
    flower(0.42, 0.33, AppColors.pink);
    flower(0.58, 0.58, Colors.white);
    flower(0.14, 0.78, Colors.white);
    flower(0.84, 0.22, AppColors.pink);
    flower(0.55, 0.78, AppColors.pink);
    flower(0.9, 0.62, Colors.white);
    flower(0.4, 0.07, Colors.white);

    // ---- the path, from the bottom up through every stop ----
    final pts = <Offset>[
      Offset(w * 0.5, h),
      for (final s in _stops) Offset(s.x * w, s.y * h + 44),
    ];
    final path = _smooth(pts);
    Paint stroke(Color c, double width) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, stroke(AppColors.foreground, 44));
    canvas.drawPath(path, stroke(const Color(0xFFF6CC73), 36));
    canvas.drawPath(path, stroke(const Color(0xFFFFE29A), 26));
    // dashed cream line down the middle
    final dash = stroke(Colors.white.withValues(alpha: 0.85), 4);
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 22) {
        canvas.drawPath(m.extractPath(d, d + 11), dash);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) => old.w != w || old.h != h;
}
