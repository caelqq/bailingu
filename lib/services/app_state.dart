import 'package:flutter/foundation.dart';

import '../models/word.dart';

// ============================================================
// APP DATA  (from store.tsx)  -- lives in memory for now.
// Saving to the device comes in a later step.
// ============================================================
class Session {
  Session({required this.at, required this.coop, required this.words});
  final DateTime at;
  final bool coop;
  final List<String> words;
}

class AppState extends ChangeNotifier {
  bool family = true; // true = "Uban sa Ginikanan"
  int stars = 12;
  int familyStars = 0;
  final List<String> built = [];
  final List<Word> custom = [];
  final List<Session> sessions = [];
  final Map<String, int> struggles = {};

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

  void finish(List<String> words, bool coop) {
    stars += 3;
    if (coop) familyStars += 3;
    for (final w in words) {
      if (!built.contains(w)) built.add(w);
    }
    sessions.add(Session(at: DateTime.now(), coop: coop, words: words));
    notifyListeners();
  }

  void struggle(String part) {
    struggles[part] = (struggles[part] ?? 0) + 1;
    notifyListeners();
  }
}

/// The one shared copy of the app's data.
final app = AppState();
