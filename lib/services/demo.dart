import 'package:flutter/foundation.dart';

import '../models/word.dart';
import 'app_state.dart';

/// Only used for screenshots (build with --dart-define=SHOTS=true).
/// Fills the app with sample progress so the dashboard can be reviewed.
const bool kShots = bool.fromEnvironment('SHOTS');

void seedDemo() {
  if (app.sessions.isNotEmpty) return;
  final now = DateTime.now();
  const perDay = {0: 2, 1: 1, 2: 3, 4: 1, 5: 2};
  perDay.forEach((daysAgo, count) {
    for (var i = 0; i < count; i++) {
      app.sessions.add(
        Session(
          at: now.subtract(Duration(days: daysAgo, hours: i)),
          coop: i.isEven,
          words: const ['iro'],
        ),
      );
    }
  });
  app.built.addAll(['iro', 'balay', 'kabayo', 'iring', 'manok']);
  app.struggles.addAll({'ro': 3, 'lay': 2, 'ba': 1});
  app.stars = 21;
  app.familyStars = 7;
  app.addWord(
    const Word(
      id: 'custom-buwan',
      text: 'buwan',
      parts: ['bu', 'wan'],
      picture: 'word',
    ),
  );
}

/// Screenshots only: pretend the phone is this wide (e.g. ?w=340).
final ValueNotifier<double?> debugPhoneWidth = ValueNotifier<double?>(null);

/// Screenshots only: text size (e.g. ?ts=1.3).
final ValueNotifier<double> debugTextScale = ValueNotifier<double>(1);
