import 'package:flutter/foundation.dart' show Uint8List;

// ============================================================
// WORDS  (from words.ts)
// ============================================================
class Word {
  const Word({
    required this.id,
    required this.text,
    required this.parts,
    required this.picture,
    this.audio,
    this.photo,
  });
  final String id;
  final String text;
  final List<String> parts; // the syllables, e.g. ['i', 'ro']
  final String picture; // 'dog', 'cat', 'horse', 'house' or 'word'
  final String? audio; // path/link of the family's recorded voice
  final Uint8List? photo; // the photo the family picked
}

const firstWord = Word(
  id: 'iro',
  text: 'iro',
  parts: ['i', 'ro'],
  picture: 'dog',
);

Word _fromSplit(String split) {
  final parts = split.split('-');
  final text = parts.join();
  return Word(id: text, text: text, parts: parts, picture: 'word');
}

final List<Word> kWords = [
  firstWord,
  const Word(id: 'iring', text: 'iring', parts: ['i', 'ring'], picture: 'cat'),
  const Word(
    id: 'kabayo',
    text: 'kabayo',
    parts: ['ka', 'ba', 'yo'],
    picture: 'horse',
  ),
  const Word(
    id: 'balay',
    text: 'balay',
    parts: ['ba', 'lay'],
    picture: 'house',
  ),
  for (final s in [
    'lo-la',
    'lo-lo',
    'ma-nok',
    'ba-ka',
    'i-sda',
    'sa-ging',
    'bu-lak',
    'tu-big',
    'ga-tas',
    'man-gga',
    'ad-law',
  ])
    _fromSplit(s),
];

/// How many words the family can add (not counting the starter words).
const int maxCustomWords = 5;

/// Splits a typed word into syllables (same rule as the React app).
List<String> splitWord(String text) {
  final cleaned = text.toLowerCase().trim();
  for (final w in kWords) {
    if (w.text == cleaned) return w.parts;
  }
  final re = RegExp(
    r'[^aeiou]*[aeiou](?:ng|[bcdfghjklmnpqrstvwxyz](?=[^aeiou]|$))?',
  );
  final found = re.allMatches(cleaned).map((m) => m.group(0)!).toList();
  return found.isEmpty ? [cleaned] : found;
}
