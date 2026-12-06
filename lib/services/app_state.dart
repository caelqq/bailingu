import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/word.dart';

// ============================================================
// APP DATA  -- lives in memory for now.
// Saving to the device comes in Stage B.
// ============================================================
class Session {
  Session({required this.at, required this.coop, required this.words});
  final DateTime at;
  final bool coop;
  final List<String> words;
}

/// What a finished game gave the player (shown on the results screen).
class GameResult {
  const GameResult({
    required this.starsEarned,
    required this.newWords,
    required this.newBadge,
  });
  final int starsEarned;

  /// Words built for the very first time in this game.
  final List<String> newWords;

  /// A new family sticker was unlocked in this game.
  final bool newBadge;
}

/// How many family stickers are unlocked (one per 3 family stars, up to 3).
int stickersUnlocked(int familyStars) => math.min(3, familyStars ~/ 3);

class AppState extends ChangeNotifier {
  bool family = true; // true = "Uban sa Ginikanan"
  int stars = 0;
  int familyStars = 0;
  final List<String> built = [];
  final List<Word> custom = [];
  final List<Session> sessions = [];
  final Map<String, int> struggles = {};

  /// Starter words that are open from the very beginning.
  static const openAtStart = {'iro', 'balay', 'lola'};

  /// Is this starter word in the child's collection yet?
  bool isUnlocked(Word w) => openAtStart.contains(w.id) || built.contains(w.id);

  int get unlockedCount => kWords.where(isUnlocked).length;

  void setFamily(bool v) {
    family = v;
    notifyListeners();
  }

  void addWord(Word word) {
    custom.removeWhere((w) => w.id == word.id);
    custom.add(word);
    notifyListeners();
  }

  void removeWord(String id) {
    custom.removeWhere((w) => w.id == id);
    notifyListeners();
  }

  GameResult finish(List<String> words, bool coop) {
    const earned = 3;
    final badgesBefore = stickersUnlocked(familyStars);
    stars += earned;
    if (coop) familyStars += earned;
    final fresh = <String>[];
    for (final w in words) {
      if (!built.contains(w)) {
        built.add(w);
        fresh.add(w);
      }
    }
    sessions.add(Session(at: DateTime.now(), coop: coop, words: words));
    notifyListeners();
    return GameResult(
      starsEarned: earned,
      newWords: fresh,
      newBadge: coop && stickersUnlocked(familyStars) > badgesBefore,
    );
  }

  void struggle(String part) {
    struggles[part] = (struggles[part] ?? 0) + 1;
    notifyListeners();
  }

  // ---------- numbers for the progress screen ----------

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Games played on each of the last 7 days (oldest first, today last).
  List<int> gamesPerDay() {
    final today = _day(DateTime.now());
    return [
      for (var i = 6; i >= 0; i--)
        sessions
            .where((s) => _day(s.at) == today.subtract(Duration(days: i)))
            .length,
    ];
  }

  /// Days in a row with at least one game (today may still be empty).
  int get streak {
    final days = sessions.map((s) => _day(s.at)).toSet();
    var day = _day(DateTime.now());
    if (!days.contains(day)) day = day.subtract(const Duration(days: 1));
    var n = 0;
    while (days.contains(day)) {
      n++;
      day = day.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// Syllables from built words that were never a problem, most common first.
  List<String> get strongSyllables {
    final count = <String, int>{};
    for (final id in built) {
      final w = [...kWords, ...custom].where((w) => w.id == id);
      for (final word in w) {
        for (final p in word.parts) {
          if (!struggles.containsKey(p)) count[p] = (count[p] ?? 0) + 1;
        }
      }
    }
    final list = count.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list.map((e) => e.key).toList();
  }
}

/// The one shared copy of the app's data.
final app = AppState();
