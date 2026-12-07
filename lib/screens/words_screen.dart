import 'package:flutter/material.dart';

import '../models/word.dart';
import '../services/app_state.dart';
import '../services/audio.dart';
import '../strings.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

// ============================================================
// WORD LIST SCREEN  ("Among Pulong")  -- a sticker book.
// Words the child has built are colorful stickers; the others are
// waiting in the book as locked slots.
// ============================================================
const _stickerColors = [
  Color(0xFFFFE9A0), // sun
  Color(0xFFBDEBDD), // mint
  Color(0xFFFFD2C4), // peach
  Color(0xFFD9D0FF), // lilac
  Color(0xFFC8E8FF), // sky
];

class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final custom = app.custom;
        final full = custom.length >= maxCustomWords;
        final total = kWords.length;
        final have = app.unlockedCount;
        // Show every collected word, but only the next 2 locked ones, so a new
        // player sees a friendly book, not a wall of locks.
        final lockedIdx = [
          for (var i = 0; i < kWords.length; i++)
            if (!app.isUnlocked(kWords[i])) i,
        ];
        final shown = [
          for (var i = 0; i < kWords.length; i++)
            if (app.isUnlocked(kWords[i]) || lockedIdx.take(2).contains(i)) i,
        ];
        final hidden = lockedIdx.length - 2;

        return ScreenScaffold(
          gap: AppSpace.lg,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      S.wordsTitle,
                      style: display(AppText.display, height: 1.05),
                    ),
                  ),
                ),
              ],
            ),
            _CollectionBar(have: have, total: total),
            LayoutBuilder(
              builder: (context, box) {
                final cardWidth = (box.maxWidth - AppSpace.gridGap) / 2;
                return Wrap(
                  spacing: AppSpace.gridGap,
                  runSpacing: AppSpace.lg + 2,
                  children: [
                    for (final i in shown)
                      SizedBox(
                        width: cardWidth,
                        child: WordCard(
                          word: kWords[i],
                          tint: _stickerColors[i % _stickerColors.length],
                          locked: !app.isUnlocked(kWords[i]),
                          tilt: i.isEven ? -0.012 : 0.012,
                        ),
                      ),
                    if (hidden > 0)
                      SizedBox(
                        width: cardWidth,
                        height: 176,
                        child: _MoreCard(count: hidden),
                      ),
                  ],
                );
              },
            ),
            // ---- the family's own words ----
            Row(
              children: [
                Expanded(
                  child: Text(S.myWords, style: display(AppText.title)),
                ),
                Text(
                  '${custom.length}/$maxCustomWords',
                  style: body(AppText.small, color: AppColors.muted),
                ),
              ],
            ),
            if (custom.isEmpty)
              _EmptyCustom(onAdd: () => goTo(context, '/add-word'))
            else
              LayoutBuilder(
                builder: (context, box) {
                  final cardWidth = (box.maxWidth - AppSpace.gridGap) / 2;
                  return Wrap(
                    spacing: AppSpace.gridGap,
                    runSpacing: AppSpace.lg + 2,
                    children: [
                      for (var i = 0; i < custom.length; i++)
                        SizedBox(
                          width: cardWidth,
                          child: WordCard(
                            word: custom[i],
                            tint: _stickerColors[(i + 2) % _stickerColors.length],
                            onRemove: () => _remove(context, custom[i]),
                          ),
                        ),
                      SizedBox(
                        width: cardWidth,
                        height: 176,
                        child: Opacity(
                          opacity: full ? 0.45 : 1,
                          child: ToyButton(
                            color: AppColors.primary,
                            radius: AppRadius.xl,
                            semanticLabel: S.addWord,
                            onTap: () {
                              if (full) {
                                showToySnack(
                                  context,
                                  // REVIEW: medium: 'papasa'
                                  'Hangtod $maxCustomWords ra ka bag-ong pulong. Papasa una ang usa.',
                                );
                              } else {
                                goTo(context, '/add-word');
                              }
                            },
                            child: const Icon(
                              Icons.add_rounded,
                              size: 56,
                              color: AppColors.foreground,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
          ],
        );
      },
    );
  }

  void _remove(BuildContext context, Word word) {
    app.removeWord(word.id);
    showToySnack(
      context,
      'Natangtang ang "${word.text}"',
      duration: const Duration(seconds: 4),
      // REVIEW: medium: English 'undo'
      actionLabel: 'I-undo',
      onAction: () => app.addWord(word),
    );
  }
}

/// "5 / 15 nakolekta" with a progress bar.
class _CollectionBar extends StatelessWidget {
  const _CollectionBar({required this.have, required this.total});
  final int have;
  final int total;

  @override
  Widget build(BuildContext context) {
    return ToySurface(
      radius: AppRadius.xl,
      depth: AppShadow.small,
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Row(
        children: [
          ToySurface(
            color: AppColors.yellow,
            radius: AppRadius.pill,
            depth: 0,
            borderWidth: AppBorder.thin,
            constraints: const BoxConstraints.tightFor(width: 54, height: 54),
            child: const Icon(
              Icons.auto_stories_rounded,
              size: 28,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$have / $total ${S.collected}',
                  style: display(AppText.large, height: 1.1),
                ),
                const SizedBox(height: AppSpace.sm),
                ProgressBar(value: total == 0 ? 0 : have / total),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCustom extends StatelessWidget {
  const _EmptyCustom({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: DashedPainter(radius: AppRadius.xl),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          children: [
            const Mascot(width: 110, mood: MascotMood.idle),
            const SizedBox(height: AppSpace.sm),
            Text(
              S.addFirstWord,
              textAlign: TextAlign.center,
              style: display(AppText.large, height: 1.15),
            ),
            const SizedBox(height: 4),
            Text(
              S.addWordBody,
              textAlign: TextAlign.center,
              style: body(
                AppText.small,
                color: AppColors.muted,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            ToyButton(
              color: AppColors.primary,
              onTap: onAdd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.add_rounded,
                    size: 26,
                    color: AppColors.foreground,
                  ),
                  const SizedBox(width: 6),
                  Text(S.addWord, style: display(AppText.large)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One sticker: a picture on a white "sticker paper", the word, and a speaker.
class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.word,
    required this.tint,
    this.onRemove,
    this.locked = false,
    this.tilt = 0,
  });
  final Word word;
  final Color tint;
  final bool locked;
  final double tilt;

  /// If this is set, the card is a word the family added: it gets an X button.
  final VoidCallback? onRemove;

  bool get isCustom => onRemove != null;

  /// A word the family added that has no recorded voice yet.
  bool get noSound => isCustom && word.audio == null;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tilt,
      child: Stack(
        children: [
          ToyCard(
            color: locked ? AppColors.secondary : tint,
            radius: AppRadius.xl,
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // the white sticker paper
                Container(
                  height: 92,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: locked ? const Color(0xFFE6DFCD) : Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.lg - 3),
                    border: Border.all(
                      color: AppColors.foreground.withValues(alpha: 0.15),
                      width: AppBorder.thin,
                    ),
                  ),
                  child: Center(
                    child: locked
                        ? const Icon(
                            Icons.lock_rounded,
                            size: 34,
                            color: AppColors.muted,
                          )
                        : WordPicture(
                            kind: word.picture,
                            label: word.text,
                            photo: word.photo,
                            width: 120,
                            height: 80,
                          ),
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            locked ? '???' : word.text,
                            maxLines: 1,
                            softWrap: false,
                            style: display(
                              AppText.title - 1,
                              color: locked
                                  ? AppColors.muted
                                  : AppColors.foreground,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: noSound || locked ? 0.4 : 1,
                      child: ToyButton(
                        circle: true,
                        size: AppSize.iconButton - 4,
                        color: AppColors.teal,
                        depth: AppShadow.small,
                        semanticLabel: S.playSound,
                        onTap: () {
                          if (locked) {
                            showToySnack(context, S.wordLocked);
                          } else if (noSound) {
                            showToySnack(
                              context,
                              // REVIEW: medium
                              "Wala pa'y tingog kini nga pulong",
                              duration: const Duration(seconds: 2),
                            );
                          } else {
                            speakWord(word);
                          }
                        },
                        child: const Icon(
                          Icons.volume_up_rounded,
                          size: 28,
                          color: AppColors.foreground,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (isCustom)
            Positioned(
              top: 2,
              left: 2,
              child: RemoveDot(onTap: onRemove!, label: S.removeWord),
            ),
        ],
      ),
    );
  }
}

/// "+10 more words are waiting": a mystery card at the end of the collection.
class _MoreCard extends StatelessWidget {
  const _MoreCard({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: DashedPainter(radius: AppRadius.xl),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('+$count', style: display(AppText.display)),
            Text(
              S.moreWordsWaiting,
              textAlign: TextAlign.center,
              style: body(
                AppText.small,
                color: AppColors.muted,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
