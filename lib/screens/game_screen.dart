import 'dart:async';

import 'package:flutter/material.dart';

import '../services/audio.dart';
import '../models/word.dart';
import '../services/app_state.dart';
import 'results_screen.dart';
import '../strings.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

// ============================================================
// GAME OPTIONS  (the 3 settings the games menu sends in)
// ============================================================
class GameOptions {
  const GameOptions({
    this.coop = false, // "Panag-unay nga Dula" (parent + child)
    this.listen = false, // "Pangitaa ang Tunog" (audio-only prompt)
    this.challenge = false, // "Hagit sa Ginikanan"
  });
  final bool coop;
  final bool listen;
  final bool challenge;
}

// ============================================================
// SYLLABLE TILES
// ============================================================
class Tile {
  const Tile({required this.id, required this.part, required this.color});
  final String id;
  final String part;
  final Color color;
}

/// The word's syllables plus a couple of wrong ones, in a fixed shuffled order.
List<Tile> tilesFor(Word word) {
  final distractors = [
    'ma',
    'su',
  ].where((p) => !word.parts.contains(p)).toList();
  final parts = [...word.parts, ...distractors];
  final order = parts.length == 4
      ? [2, 0, 3, 1]
      : parts.length == 5
      ? [3, 1, 4, 0, 2]
      : List.generate(parts.length, (i) => i);
  const colors = [AppColors.yellow, AppColors.teal, AppColors.pink, AppColors.primary, AppColors.card];
  return [
    for (var i = 0; i < order.length; i++)
      Tile(
        id: '${word.id}-${order[i]}',
        part: parts[order[i]],
        color: colors[i % 5],
      ),
  ];
}

// ============================================================
// GAME SCREEN  ("Buhat og Pulong")
// ============================================================
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, this.options = const GameOptions()});
  final GameOptions options;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final List<Word> bank;
  int round = 0;
  final Map<int, String> filled = {}; // slot number -> syllable placed there
  final List<String> used = []; // tile ids already placed
  String? hint; // tile id that is glowing
  String? retry; // tile id that was wrong
  String feedback = 'idle'; // 'idle' | 'retry' | 'correct'
  late String prompt; // 'both' | 'audio' | 'picture'
  bool turns = false;
  late bool parentFirst;
  final List<Timer> timers = [];

  GameOptions get o => widget.options;
  Word get word => bank[round];
  bool get complete => filled.length == word.parts.length;

  int get nextIndex {
    for (var i = 0; i < word.parts.length; i++) {
      if (!filled.containsKey(i)) return i;
    }
    return -1;
  }

  @override
  void initState() {
    super.initState();
    prompt = o.listen ? 'audio' : 'both';
    parentFirst = o.challenge;
    final recorded = app.custom.where((w) => w.audio != null).toList();
    bank = (o.challenge && recorded.isNotEmpty)
        ? [...recorded, ...kWords.take(4)].take(4).toList()
        : [...kWords.take(4), ...app.custom];
    // "Pangitaa ang Tunog" has no picture, so the child must HEAR the word.
    if (o.listen) _sayWordSoon();
  }

  /// Say the current word shortly after the screen shows (never blocks input).
  void _sayWordSoon() {
    timers.add(
      Timer(const Duration(milliseconds: 500), () {
        if (mounted) speakWord(word);
      }),
    );
  }

  @override
  void dispose() {
    for (final t in timers) {
      t.cancel();
    }
    super.dispose();
  }

  // ---------- game logic ----------

  void attempt(Tile tile, int index) {
    final expected = word.parts[index];
    if (complete || filled.containsKey(index)) return;
    speak(tile.part);

    if (tile.part != expected) {
      setState(() {
        retry = tile.id;
        feedback = 'retry';
      });
      app.struggle(expected);
      timers.add(
        Timer(const Duration(milliseconds: 900), () {
          if (mounted) setState(() => retry = null);
        }),
      );
      return;
    }

    setState(() {
      filled[index] = tile.part;
      used.add(tile.id);
      hint = null;
      feedback = filled.length == word.parts.length ? 'correct' : 'idle';
    });
    if (filled.length == word.parts.length) {
      final finished = word;
      timers.add(
        Timer(const Duration(milliseconds: 600), () => speakWord(finished)),
      );
    }
  }

  void showHint() {
    final index = nextIndex;
    if (index < 0) return;
    final tiles = tilesFor(word);
    for (final t in tiles) {
      if (t.part == word.parts[index] && !used.contains(t.id)) {
        setState(() => hint = t.id);
        speak(t.part);
        return;
      }
    }
  }

  bool _finished = false; // stops a double tap from finishing twice

  void next() {
    if (_finished) return;
    if (round == bank.length - 1) {
      _finished = true;
      app.finish(bank.map((w) => w.id).toList(), o.coop);
      goTo(
        context,
        '/results',
        arguments: ResultsArgs(coop: o.coop, word: word.text),
      );
      return;
    }
    setState(() {
      round++;
      filled.clear();
      used.clear();
      feedback = 'idle';
      hint = null;
      retry = null;
    });
    if (o.listen) _sayWordSoon();
  }

  // ---------- screen ----------

  @override
  Widget build(BuildContext context) {
    final w = word;
    final tiles = tilesFor(w);
    final parentTurn = parentFirst || (turns && round % 2 == 1);

    return ScreenScaffold(
      gap: o.coop ? 12 : 16,
      overlay: complete ? const Confetti() : null,
      children: [
        _header(),
        Text(
          o.listen ? 'Pangitaa ang Tunog' : 'Buhat og Pulong',
          textAlign: TextAlign.center,
          style: display(23, height: 1.2),
        ),
        if (o.coop) _familyStrip(parentTurn),
        _picturePanel(w),
        if (!o.coop) _promptModes(w),
        _slots(w),
        _answer(w),
        LayoutBuilder(
          builder: (context, box) {
            final tileWidth = (box.maxWidth - 3 * 11) / 4;
            return Wrap(
              spacing: 11,
              runSpacing: 16,
              children: [for (final t in tiles) _tile(t, tileWidth)],
            );
          },
        ),
        _feedbackRow(),
        if (complete)
          ToyButton(
            color: AppColors.primary,
            onTap: next,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Padayon!', style: display(24, height: 1.15)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 26, color: AppColors.foreground),
              ],
            ),
          ),
        if (o.coop) _helpPanel(w),
      ],
    );
  }

  Widget _header() {
    return SizedBox(
      height: 62,
      child: Row(
        children: [
          ToyButton(
            circle: true,
            size: AppSize.iconButton,
            semanticLabel: S.close,
            onTap: () => goTo(context, '/games'),
            child: const Icon(Icons.close, size: 26, color: AppColors.foreground),
          ),
          const Spacer(),
          for (var i = 0; i < bank.length; i++) ...[
            if (i > 0) const SizedBox(width: 9),
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.foreground, width: 2),
                color: i < round
                    ? AppColors.teal
                    : i == round
                    ? AppColors.yellow
                    : AppColors.card,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _familyStrip(bool parentTurn) {
    return SoftPanel(
      color: AppColors.accent,
      radius: AppRadius.sm + 2,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(Icons.people_outline, size: 20, color: AppColors.foreground),
          Text(
            parentTurn ? 'Turno sa Ginikanan' : 'Turno ni Ana',
            style: display(16),
          ),
          Row(
            children: [
              const Icon(Icons.favorite_border, size: 16, color: AppColors.foreground),
              const SizedBox(width: 4),
              Text('${app.familyStars}', style: display(16)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _speakerButton(Word w, double size) {
    return ToyButton(
      circle: true,
      size: size,
      semanticLabel: S.playSound,
      color: AppColors.teal,
      onTap: () => speakWord(w),
      child: Icon(
        Icons.volume_up_outlined,
        size: size > 60 ? 40 : 26,
        color: AppColors.foreground,
      ),
    );
  }

  Widget _picturePanel(Word w) {
    final audioOnly = prompt == 'audio';
    return SoftPanel(
      constraints: const BoxConstraints(minHeight: 150),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!audioOnly)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: WordPicture(
                kind: w.picture,
                label: w.text,
                photo: w.photo,
                width: 175,
                height: o.coop ? 100 : 125,
              ),
            ),
          if (audioOnly)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: _speakerButton(w, 90),
            )
          else if (prompt != 'picture')
            Positioned(right: 12, bottom: 12, child: _speakerButton(w, 56)),
        ],
      ),
    );
  }

  Widget _promptModes(Word w) {
    Widget mode(String key, IconData icon, String label, {bool say = false}) {
      return Expanded(
        child: ToyButton(
          color: prompt == key ? AppColors.yellow : AppColors.card,
          radius: 18,
          minHeight: 56,
          borderWidth: 2,
          depth: 3,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          onTap: () {
            setState(() => prompt = key);
            if (say) speakWord(w);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: AppColors.foreground),
              const SizedBox(width: 4),
              Text(label, style: body(12, weight: FontWeight.w700)),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        mode('both', Icons.visibility_outlined, 'Duha'),
        const SizedBox(width: 8),
        mode('picture', Icons.image_outlined, 'Litrato'),
        const SizedBox(width: 8),
        mode('audio', Icons.hearing, 'Tingog', say: true),
      ],
    );
  }

  Widget _slots(Word w) {
    final three = w.parts.length == 3;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < w.parts.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('+', style: display(three ? 21 : 26)),
                ),
              _slot(i, three),
            ],
          ],
        ),
      ),
    );
  }

  Widget _slot(int index, bool three) {
    final width = three ? 94.0 : 111.0;
    final height = three ? 88.0 : 95.0;
    return DragTarget<Tile>(
      onWillAcceptWithDetails: (_) => !complete && !filled.containsKey(index),
      onAcceptWithDetails: (details) => attempt(details.data, index),
      builder: (context, candidates, rejected) {
        final over = candidates.isNotEmpty;
        final part = filled[index];
        return GestureDetector(
          onTap: () {
            if (!complete) showHint();
          },
          child: CustomPaint(
            foregroundPainter: part == null ? DashedPainter(radius: 26) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: width,
              height: height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: part != null ? AppColors.teal : (over ? AppColors.accent : AppColors.card),
                borderRadius: BorderRadius.circular(26),
                border: part != null
                    ? Border.all(color: AppColors.foreground, width: 3)
                    : null,
                boxShadow: part != null
                    ? const [
                        BoxShadow(
                          color: AppColors.foreground,
                          offset: Offset(0, 6),
                          blurRadius: 0,
                        ),
                      ]
                    : null,
              ),
              child: Text(part ?? '_', style: display(three ? 35 : 42)),
            ),
          ),
        );
      },
    );
  }

  Widget _answer(Word w) {
    return SizedBox(
      height: complete ? 52 : 32,
      child: Center(
        child: Text(
          complete
              ? w.text
              : [for (var i = 0; i < w.parts.length; i++) filled[i] ?? '___']
                    .join(' · '),
          style: complete
              ? display(44, height: 1)
              : display(22, color: AppColors.muted),
        ),
      ),
    );
  }

  Widget _tileFace(Tile t, double width, {VoidCallback? onTap}) {
    return SizedBox(
      width: width,
      child: ToyButton(
        color: retry == t.id ? AppColors.pink : t.color,
        radius: 23,
        minHeight: 74,
        padding: const EdgeInsets.all(6),
        onTap: onTap,
        child: Text(t.part, style: display(29)),
      ),
    );
  }

  Widget _tile(Tile t, double width) {
    final isUsed = used.contains(t.id);
    final hinted = hint == t.id;
    Widget face = _tileFace(
      t,
      width,
      onTap: () {
        final i = nextIndex;
        if (i >= 0) attempt(t, i);
      },
    );
    if (hinted) {
      // yellow ring around the tile that the hint is pointing at
      face = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [
            BoxShadow(color: AppColors.yellow, spreadRadius: 5, blurRadius: 0),
          ],
        ),
        child: face,
      );
    }
    return Visibility(
      visible: !isUsed,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: Draggable<Tile>(
        data: t,
        onDragStarted: () => speak(t.part),
        feedback: Material(
          type: MaterialType.transparency,
          child: Transform.rotate(angle: -0.12, child: _tileFace(t, width)),
        ),
        childWhenDragging: SizedBox(width: width, height: 80),
        child: face,
      ),
    );
  }

  Widget _feedbackRow() {
    final message = feedback == 'correct'
        ? 'Maayo kaayo!'
        : feedback == 'retry'
        ? 'Sulayi pag-usab'
        : 'Ihiusa nato!';
    final bannerColor = feedback == 'correct'
        ? AppColors.accent
        : feedback == 'retry'
        ? AppColors.blush
        : AppColors.secondary;
    return Row(
      children: [
        Expanded(
          child: ToySurface(
            color: bannerColor,
            radius: AppRadius.lg,
            depth: AppShadow.medium,
            constraints: const BoxConstraints(minHeight: 74),
            padding: const EdgeInsets.all(7),
            child: Row(
              children: [
                Mascot(
                  width: 55,
                  height: 58,
                  mood: feedback == 'correct'
                      ? MascotMood.happy
                      : feedback == 'retry'
                      ? MascotMood.thinking
                      : MascotMood.idle,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(message, style: display(20, height: 1.15)),
                ),
                if (feedback == 'correct')
                  const Icon(Icons.check, size: 22, color: AppColors.foreground),
                if (feedback == 'retry')
                  const Icon(Icons.repeat, size: 22, color: AppColors.foreground),
              ],
            ),
          ),
        ),
        if (!complete) ...[
          const SizedBox(width: 9),
          ToyButton(
            circle: true,
            size: AppSize.iconButton,
            semanticLabel: S.hint,
            color: AppColors.yellow,
            onTap: showHint,
            child: const Icon(
              Icons.lightbulb_outline,
              size: 26,
              color: AppColors.foreground,
            ),
          ),
        ],
      ],
    );
  }

  Widget _helpButton(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: ToyButton(
        color: color,
        radius: 19,
        minHeight: 58,
        padding: const EdgeInsets.all(8),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: AppColors.foreground),
            const SizedBox(height: 3),
            Text(label, style: display(14, height: 1.1)),
          ],
        ),
      ),
    );
  }

  Widget _helpPanel(Word w) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DashedLine(),
        const SizedBox(height: 14),
        Row(
          children: [
            const Icon(Icons.people_outline, size: 24, color: AppColors.foreground),
            const SizedBox(width: 8),
            Text('Tabang sa Ginikanan', style: display(22, height: 1.2)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _helpButton(Icons.lightbulb_outline, 'Tabang', AppColors.yellow, showHint),
            const SizedBox(width: 8),
            _helpButton(
              Icons.mic_none,
              'Imong tingog',
              AppColors.card,
              () => comingSoon(context),
            ),
            const SizedBox(width: 8),
            _helpButton(
              Icons.menu_book_outlined,
              'Basaha kini',
              AppColors.teal,
              () => speakWord(w),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // The whole row is tappable (not just the tiny box) so it is easy to hit.
        Semantics(
          checked: turns,
          label: 'Magpulipuli ta og turno',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() {
              turns = !turns;
              parentFirst = false;
            }),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.minTap),
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    IgnorePointer(
                      child: Checkbox(value: turns, onChanged: (_) {}),
                    ),
                    const SizedBox(width: AppSpace.xs),
                    Expanded(
                      child: Text('Magpulipuli ta og turno', style: body(13)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
