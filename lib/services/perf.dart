import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'perf_clock_stub.dart' if (dart.library.js_interop) 'perf_clock_web.dart';
import 'settings.dart';

/// Build with `--dart-define=PERF=true` to print frame statistics to the
/// console (used to measure speed; normal builds print nothing).
const bool kPerf = bool.fromEnvironment('PERF');

/// Watches frame times. Two jobs:
///  1. "Light effects" fallback: if many frames in a row are slow, quietly
///     switch decorative animation down so weak computers stay smooth.
///  2. With PERF=true, prints first-frame time and a frame-time summary.
class PerfMonitor {
  PerfMonitor._();

  /// A frame slower than this (ms) counts as slow.
  static const slowMs = 24.0;

  /// This many slow frames in a row switch the light mode on.
  static const slowRun = 40;

  static bool _started = false;
  static int _run = 0;
  static DateTime? _firstFrame;
  static final List<double> _span = [];
  static final List<double> _build = [];
  static final List<double> _raster = [];
  static bool _reported = false;

  static void start() {
    if (_started) return;
    _started = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  static void _onTimings(List<FrameTiming> timings) {
    final now = DateTime.now();
    if (_firstFrame == null) {
      _firstFrame = now;
      if (kPerf) {
        debugPrint('PERF first-frame-ms=${pageMillis().toStringAsFixed(0)}');
        Timer(const Duration(seconds: 12), _report);
      }
    }
    final sinceFirst = now.difference(_firstFrame!);
    for (final t in timings) {
      final ms = t.totalSpan.inMicroseconds / 1000;
      // The first seconds always include loading work; do not judge them.
      if (sinceFirst < const Duration(seconds: 3)) continue;
      if (kPerf && sinceFirst < const Duration(seconds: 11)) {
        _span.add(ms);
        _build.add(t.buildDuration.inMicroseconds / 1000);
        _raster.add(t.rasterDuration.inMicroseconds / 1000);
      }
      if (ms > slowMs) {
        if (++_run >= slowRun && !AppSettings.lightAuto.value) {
          AppSettings.lightAuto.value = true;
          if (kPerf) debugPrint('PERF light-effects switched ON automatically');
        }
      } else {
        _run = 0;
      }
    }
  }

  static void _report() {
    if (_reported || _span.isEmpty) return;
    _reported = true;
    String stats(List<double> v) {
      final s = [...v]..sort();
      final avg = v.reduce((a, b) => a + b) / v.length;
      double p(double q) => s[((s.length - 1) * q).round()];
      return 'avg=${avg.toStringAsFixed(1)} p95=${p(0.95).toStringAsFixed(1)} '
          'p99=${p(0.99).toStringAsFixed(1)} worst=${s.last.toStringAsFixed(1)}';
    }

    final over = _span.where((x) => x > slowMs).length;
    debugPrint(
      'PERF frames=${_span.length} fps=${(_span.length / 8).toStringAsFixed(1)} '
      'total[${stats(_span)}]',
    );
    debugPrint(
      'PERF build[${stats(_build)}] raster[${stats(_raster)}] '
      'over${slowMs.toInt()}ms=$over',
    );
  }
}
