import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/word.dart';
import '../services/app_state.dart';
import '../services/audio.dart';
import '../strings.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'results_screen.dart';

// ============================================================
// GAME OPTIONS  (the 3 settings the games menu sends in)
// ============================================================
class GameOptions {
  const GameOptions({
    this.coop = false, // "Panag-unay nga Dula" (parent + child)
    this.listen = false, // "Pangitaa ang Tunog" (audio-only prompt)
    this.challenge = false, // "Hagit sa Ginikanan"
    this.demoFill = false, // screenshots only: start with the word built
    this.demoWord, // screenshots only: play just this word
  });
  final bool coop;
  final bool listen;
  final bool challenge;
  final bool demoFill;
  final String? demoWord;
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
  const colors = [
    AppColors.yellow,
    AppColors.teal,
    AppColors.pink,
    AppColors.primary,
    Color(0xFFB7A6FF),
  ];
  return [
    for (var i = 0; i < order.length; i++)
      Tile(
        id: '${word.id}-${order[i]}',
        part: parts[order[i]],
        color: colors[i % colors.length],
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
  late List<Word> bank;
  int round = 0;
  final Map<int, String> filled = {}; // slot number -> syllable placed there
  final List<String> used = []; // tile ids already placed
  String? hint; // tile id that is glowing
  String? retry; // tile id that was wrong
  final Map<String, int> shakes = {}; // tile id -> how many wrong tries
  final Map<int, int> bursts = {}; // slot number -> sparkle count
  String feedback = 'idle'; // 'idle' | 'retry' | 'correct'
  late String prompt; // 'both' | 'audio' | 'picture'
  bool turns = false;
  late bool parentFirst;
  final List<Timer> timers = [];
  bool _finished = false; // stops a double tap from finishing twice

  /// The narrowest a syllable tile may be before tiles flow onto two rows.
  static const _minTile = 68.0;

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
    if (o.demoWord != null) {
      final w = o.demoWord!;
      bank = [
        kWords.firstWhere(
          (k) => k.text == w,
          orElse: () =>
              Word(id: w, text: w, parts: splitWord(w), picture: 'word'),
        ),
      ];
    }
    if (o.demoFill) {
      for (var i = 0; i < word.parts.length; i++) {
        filled[i] = word.parts[i];
      }
      used.addAll(tilesFor(word).where((t) => word.parts.contains(t.part)).map((t) => t.id));
      feedback = 'correct';
    }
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
      HapticFeedback.lightImpact();
      setState(() {
        retry = tile.id;
        shakes[tile.id] = (shakes[tile.id] ?? 0) + 1;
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

    HapticFeedback.mediumImpact();
    setState(() {
      filled[index] = tile.part;
      used.add(tile.id);
      bursts[index] = (bursts[index] ?? 0) + 1;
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

  void next() {
    if (_finished) return;
    if (round == bank.length - 1) {
      _finished = true;
      final result = app.finish(bank.map((w) => w.id).toList(), o.coop);
      goTo(
        context,
        '/results',
        arguments: ResultsArgs(coop: o.coop, word: word.text, result: result),
      );
      return;
    }
    setState(() {
      round++;
      filled.clear();
      used.clear();
      bursts.clear();
      shakes.clear();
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
    final r = 'r$round'; // new keys each round, so things animate in again

    return ScreenScaffold(
      gap: o.coop ? AppSpace.md : AppSpace.lg,
      overlay: complete ? const Confetti() : null,
      children: [
        _header(),
        if (o.coop) _familyStrip(parentTurn),
        KeyedSubtree(key: ValueKey('$r-pic'), child: _picturePanel(w)),
        if (!o.coop) _promptModes(w),
        KeyedSubtree(
          key: ValueKey('$r-slots'),
          child: Column(
            children: [_slots(w), const SizedBox(height: AppSpace.sm), _answer(w)],
          ),
        ),
        KeyedSubtree(
          key: ValueKey('$r-tiles'),
          child: LayoutBuilder(
            builder: (context, box) {
              // Syllable text must never wrap. If every tile can be at least
              // _minTile wide, use one row; otherwise flow into two centered rows.
              const gap = 11.0;
              final n = tiles.length;
              final oneRow = (box.maxWidth - (n - 1) * gap) / n >= _minTile;
              final perRow = oneRow ? n : (n / 2).ceil();
              final tileWidth = ((box.maxWidth - (perRow - 1) * gap) / perRow)
                  .floorToDouble()
                  .clamp(_minTile, 140.0);
              return Wrap(
                alignment: WrapAlignment.center,
                spacing: gap,
                runSpacing: AppSpace.lg,
                children: [for (final t in tiles) _tile(t, tileWidth)],
              );
            },
          ),
        ),
        _feedbackRow(),
        if (complete)
          PopIn(
            key: ValueKey('$r-next'),
            child: ToyButton(
              color: AppColors.primary,
              onTap: next,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Padayon!', style: display(AppText.title, height: 1.15)),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 28,
                    color: AppColors.foreground,
                  ),
                ],
              ),
            ),
          ),
        if (o.coop) _helpPanel(w),
      ],
    );
  }

  /// Close button + a path of stars: one star per word in this game.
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
            child: const Icon(
              Icons.close_rounded,
              size: 28,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Semantics(
              label: 'Pulong ${round + 1} sa ${bank.length}',
              child: ExcludeSemantics(child: _starPath()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _starPath() {
    final n = bank.length;
    return Row(
      children: [
        for (var i = 0; i < n; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: i <= round && (i < round || complete)
                      ? AppColors.teal
                      : AppColors.foreground.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          _pathStar(i),
        ],
      ],
    );
  }

  Widget _pathStar(int i) {
    final done = i < round || (i == round && complete);
    final star = OutlinedStar(
      size: i == round ? 30 : 24,
      color: done
          ? AppColors.yellow
          : i == round
          ? AppColors.card
          : const Color(0xFFE3DCC8),
    );
    return i == round && !complete ? Pulse(child: star) : star;
  }

  Widget _familyStrip(bool parentTurn) {
    return ToySurface(
      color: AppColors.accent,
      radius: AppRadius.pill,
      depth: AppShadow.tiny,
      borderWidth: AppBorder.thin,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(
            Icons.people_rounded,
            size: 22,
            color: AppColors.foreground,
          ),
          Flexible(
            child: Text(
              parentTurn ? S.parentTurn : S.childTurn,
              style: display(AppText.normal),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            children: [
              const Icon(
                Icons.favorite_rounded,
                size: 18,
                color: AppColors.flame,
              ),
              const SizedBox(width: 4),
              Text('${app.familyStars}', style: display(AppText.normal)),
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
        Icons.volume_up_rounded,
        size: size > 60 ? 42 : 28,
        color: AppColors.foreground,
      ),
    );
  }

  /// The big picture card, with a warm glow behind the picture.
  Widget _picturePanel(Word w) {
    final audioOnly = prompt == 'audio';
    final pictureHeight = o.coop ? 112.0 : 150.0;
    return ToySurface(
      radius: 36,
      constraints: BoxConstraints(minHeight: o.coop ? 150 : 190),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(33),
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, 0.1),
              radius: 0.85,
              colors: [Color(0xFFFFEDB0), Color(0xFFFFFBEA), Colors.white],
              stops: [0, 0.55, 1],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
                child: audioOnly
                    ? Pulse(child: _speakerButton(w, 96))
                    : WordPicture(
                        kind: w.picture,
                        label: w.text,
                        photo: w.photo,
                        width: 220,
                        height: pictureHeight,
                      ),
              ),
              if (!audioOnly && prompt != 'picture')
                Positioned(
                  right: AppSpace.md,
                  bottom: AppSpace.md,
                  child: _speakerButton(w, AppSize.iconButton),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// "Duha / Litrato / Tingog": what the child sees and hears.
  Widget _promptModes(Word w) {
    const keys = ['both', 'picture', 'audio'];
    return SegmentedPill(
      labels: const ['Duha', 'Litrato', 'Tingog'],
      icons: const [
        Icons.visibility_rounded,
        Icons.image_rounded,
        Icons.hearing_rounded,
      ],
      selected: keys.indexOf(prompt),
      onChanged: (i) {
        setState(() => prompt = keys[i]);
        if (keys[i] == 'audio') speakWord(w);
      },
    );
  }

  Widget _slots(Word w) {
    final three = w.parts.length >= 3;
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
                  child: Text(
                    '+',
                    style: display(three ? 24 : 30, color: AppColors.muted),
                  ),
                ),
              _slot(i, three),
            ],
          ],
        ),
      ),
    );
  }

  Widget _slot(int index, bool three) {
    final width = three ? 94.0 : 116.0;
    final height = three ? 92.0 : 100.0;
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
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // The slot lights up when a tile hovers over it.
              AnimatedScale(
                duration: AppMotion.normal,
                curve: AppMotion.springy,
                scale: over ? 1.08 : 1,
                child: part != null
                    ? PopIn(
                        key: ValueKey('f$round-$index'),
                        duration: const Duration(milliseconds: 380),
                        child: ToySurface(
                          color: AppColors.teal,
                          radius: AppRadius.lg,
                          constraints: BoxConstraints.tightFor(
                            width: width,
                            height: height,
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  part,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: display(three ? 38 : 46),
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    : CustomPaint(
                        foregroundPainter: DashedPainter(radius: 28),
                        child: AnimatedContainer(
                          duration: AppMotion.normal,
                          width: width,
                          height: height,
                          decoration: BoxDecoration(
                            color: over
                                ? AppColors.yellow
                                : AppColors.card.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(AppRadius.xl - 2),
                            boxShadow: over
                                ? [
                                    BoxShadow(
                                      color: AppColors.yellow.withValues(
                                        alpha: 0.7,
                                      ),
                                      blurRadius: 18,
                                      spreadRadius: 3,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.add_rounded,
                              size: 34,
                              color: AppColors.foreground.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              Positioned.fill(
                child: SparkleBurst(burst: bursts[index] ?? 0, radius: 70),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _answer(Word w) {
    return SizedBox(
      height: 56,
      child: Center(
        child: complete
            ? PopIn(
                key: ValueKey('ans$round'),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    w.text,
                    maxLines: 1,
                    softWrap: false,
                    style: display(AppText.hero, height: 1),
                  ),
                ),
              )
            : Text(
                [for (var i = 0; i < w.parts.length; i++) filled[i] ?? '___']
                    .join(' · '),
                style: display(AppText.large, color: AppColors.muted),
              ),
      ),
    );
  }

  /// A syllable block: glossy, chunky, like a candy-colored toy block.
  Widget _tileFace(Tile t, double width, {VoidCallback? onTap}) {
    return SizedBox(
      width: width,
      child: ToyButton(
        color: retry == t.id ? AppColors.blush : t.color,
        radius: AppRadius.lg - 3,
        minHeight: 78,
        padding: const EdgeInsets.all(6),
        onTap: onTap,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            t.part,
            maxLines: 1,
            softWrap: false,
            style: display(AppText.heading + 3),
          ),
        ),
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
    face = Shake(shakes: shakes[t.id] ?? 0, child: face);
    if (hinted) {
      // pulsing yellow glow around the tile the hint points at
      face = Pulse(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl - 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.yellow.withValues(alpha: 0.9),
                spreadRadius: 5,
                blurRadius: 14,
              ),
            ],
          ),
          child: face,
        ),
      );
    }
    return Visibility(
      visible: !isUsed,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: Draggable<Tile>(
        data: t,
        onDragStarted: () {
          HapticFeedback.selectionClick();
          speak(t.part);
        },
        feedback: Material(
          type: MaterialType.transparency,
          child: Transform.rotate(
            angle: -0.1,
            child: Transform.scale(scale: 1.1, child: _tileFace(t, width)),
          ),
        ),
        childWhenDragging: Opacity(
          opacity: 0.25,
          child: _tileFace(t, width),
        ),
        child: face,
      ),
    );
  }

  /// The tarsier with a speech bubble, and the hint button.
  Widget _feedbackRow() {
    final message = feedback == 'correct'
        ? (round.isEven ? S.praise1 : S.praise2)
        : feedback == 'retry'
        ? S.tryAgainGently
        : S.letsJoin;
    final bubbleColor = feedback == 'correct'
        ? AppColors.accent
        : feedback == 'retry'
        ? AppColors.blush
        : AppColors.card;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Mascot(
          width: 96,
          shadow: true,
          mood: feedback == 'correct'
              ? MascotMood.cheer
              : feedback == 'retry'
              ? MascotMood.thinking
              : MascotMood.idle,
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: SpeechBubble(
            color: bubbleColor,
            minHeight: 62,
            child: AnimatedSwitcher(
              duration: AppMotion.normal,
              child: Text(
                message,
                key: ValueKey(message),
                style: display(AppText.large, height: 1.15),
              ),
            ),
          ),
        ),
        if (!complete) ...[
          const SizedBox(width: AppSpace.sm),
          ToyButton(
            circle: true,
            size: AppSize.iconButton,
            semanticLabel: S.hint,
            color: AppColors.yellow,
            onTap: showHint,
            child: const Icon(
              Icons.lightbulb_rounded,
              size: 28,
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
        radius: AppRadius.md,
        minHeight: 64,
        depth: AppShadow.small,
        padding: const EdgeInsets.all(8),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: AppColors.foreground),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: display(AppText.small, height: 1.1)),
            ),
          ],
        ),
      ),
    );
  }

  /// The parent's corner (only in family mode).
  Widget _helpPanel(Word w) {
    return ToySurface(
      color: AppColors.secondary,
      radius: AppRadius.xl,
      depth: AppShadow.small,
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.family_restroom_rounded,
                size: 26,
                color: AppColors.foreground,
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  'Tabang sa Ginikanan',
                  style: display(AppText.large, height: 1.2),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              _helpButton(
                Icons.lightbulb_rounded,
                'Tabang',
                AppColors.yellow,
                showHint,
              ),
              const SizedBox(width: AppSpace.sm),
              _helpButton(
                Icons.mic_rounded,
                'Imong tingog',
                AppColors.card,
                () => comingSoon(context),
              ),
              const SizedBox(width: AppSpace.sm),
              _helpButton(
                Icons.menu_book_rounded,
                'Basaha kini',
                AppColors.teal,
                () => speakWord(w),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          // The whole row is tappable (not just the small box).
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
                        child: Text(
                          'Magpulipuli ta og turno',
                          style: body(AppText.small),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
