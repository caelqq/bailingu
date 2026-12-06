import 'package:flutter/material.dart';

import '../services/audio.dart';
import '../models/word.dart';
import '../services/app_state.dart';
import '../strings.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

// ============================================================
// WORD LIST SCREEN  ("Among Pulong")
// ============================================================
class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        // starter words + any word the child has built
        final starter = kWords
            .where(
              (w) =>
                  const ['lola', 'iro', 'balay'].contains(w.id) ||
                  app.built.contains(w.id),
            )
            .toList();
        final custom = app.custom;
        final full = custom.length >= maxCustomWords;

        return ScreenScaffold(
          bottomNav: true,
          gap: 22,
          children: [
            ScreenHeader(
              title: 'Among Pulong',
              end: ToyButton(
                circle: true,
                size: AppSize.iconButton,
                semanticLabel: S.home,
                onTap: () => goTo(context, '/'),
                child: const Icon(
                  Icons.home_outlined,
                  size: 26,
                  color: AppColors.foreground,
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = (constraints.maxWidth - 17) / 2;
                return Wrap(
                  spacing: 17,
                  runSpacing: 22,
                  children: [
                    for (final word in starter)
                      SizedBox(
                        width: cardWidth,
                        child: WordCard(word: word),
                      ),
                    for (final word in custom)
                      SizedBox(
                        width: cardWidth,
                        child: WordCard(
                          word: word,
                          onRemove: () => _remove(context, word),
                        ),
                      ),
                    SizedBox(
                      width: cardWidth,
                      height: 173,
                      child: Opacity(
                        opacity: full ? 0.4 : 1,
                        child: ToyButton(
                          color: AppColors.primary,
                          radius: 30,
                          onTap: () {
                            if (full) {
                              _say(
                                context,
                                'Hangtod $maxCustomWords ra ka bag-ong pulong. Papasa una ang usa.',
                              );
                            } else {
                              goTo(context, '/add-word');
                            }
                          },
                          child: const Icon(
                            Icons.add,
                            size: 52,
                            color: AppColors.foreground,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            Center(
              child: Text(
                'Bag-ong pulong: ${custom.length}/$maxCustomWords',
                style: body(13, color: AppColors.muted),
              ),
            ),
          ],
        );
      },
    );
  }

  void _say(BuildContext context, String text) =>
      showToySnack(context, text, duration: const Duration(seconds: 2));

  void _remove(BuildContext context, Word word) {
    app.removeWord(word.id);
    showToySnack(
      context,
      'Natangtang ang "${word.text}"',
      duration: const Duration(seconds: 4),
      actionLabel: 'I-undo',
      onAction: () => app.addWord(word),
    );
  }
}

class WordCard extends StatelessWidget {
  const WordCard({super.key, required this.word, this.onRemove});
  final Word word;

  /// If this is set, the card is a word the family added: it gets an X button.
  final VoidCallback? onRemove;

  bool get isCustom => onRemove != null;

  /// A word the family added that has no recorded voice yet.
  bool get noSound => isCustom && word.audio == null;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ToyCard(
          radius: 30,
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 88,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(AppRadius.lg - 3),
                ),
                child: Center(
                  child: WordPicture(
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
                    child: Text(
                      word.text,
                      style: display(23),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Opacity(
                    opacity: noSound ? 0.4 : 1,
                    child: ToyButton(
                      circle: true,
                      size: AppSize.iconButton,
                      semanticLabel: S.playSound,
                      color: AppColors.teal,
                      onTap: () {
                        if (noSound) {
                          showToySnack(
                            context,
                            "Wala pa'y tingog kini nga pulong",
                            duration: const Duration(seconds: 2),
                          );
                        } else {
                          speakWord(word);
                        }
                      },
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        size: 32,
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
    );
  }
}
