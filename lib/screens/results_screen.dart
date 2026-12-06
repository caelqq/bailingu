import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../strings.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class ResultsArgs {
  const ResultsArgs({this.coop = false, this.word = 'iro', this.result});
  final bool coop;
  final String word;

  /// What this game gave the player. If null (opened by link), nothing new is shown.
  final GameResult? result;
}

// ============================================================
// RESULTS SCREEN  ("Maayo kaayo!")
// ============================================================
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key, this.args = const ResultsArgs()});
  final ResultsArgs args;

  @override
  Widget build(BuildContext context) {
    final word = args.word;
    final result = args.result;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        return ScreenScaffold(
          scene: SceneKind.full,
          gap: AppSpace.lg,
          overlay: const Confetti(),
          children: [
            const SizedBox(height: AppSpace.sm),
            // three stars pop in one by one; the middle one is bigger and raised
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const PopIn(
                  delay: Duration(milliseconds: 150),
                  child: OutlinedStar(size: 58),
                ),
                const SizedBox(width: 10),
                Transform.translate(
                  offset: const Offset(0, -14),
                  child: const PopIn(
                    delay: Duration(milliseconds: 400),
                    child: OutlinedStar(size: 80),
                  ),
                ),
                const SizedBox(width: 10),
                const PopIn(
                  delay: Duration(milliseconds: 650),
                  child: OutlinedStar(size: 58),
                ),
              ],
            ),
            Center(child: Mascot(width: 230, shadow: true, mood: MascotMood.cheer)),
            Semantics(
              header: true,
              child: Text(
                S.greatJob,
                textAlign: TextAlign.center,
                style: display(AppText.hero, height: 1.05),
              ),
            ),
            if (result != null)
              Center(
                child: PopIn(
                  delay: const Duration(milliseconds: 800),
                  child: ToySurface(
                    color: AppColors.yellow,
                    radius: AppRadius.pill,
                    depth: AppShadow.small,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const OutlinedStar(size: 24),
                        const SizedBox(width: 8),
                        Text(
                          '+${result.starsEarned} ${S.starsEarned}',
                          style: display(AppText.large),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            // Only shown when it is true: words built for the first time.
            if (result != null && result.newWords.isNotEmpty)
              ToySurface(
                color: AppColors.accent,
                radius: AppRadius.xl,
                depth: AppShadow.small,
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 22,
                          color: AppColors.foreground,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            S.newWordsTitle,
                            textAlign: TextAlign.center,
                            style: display(AppText.large, height: 1.15),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.md),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpace.sm,
                      runSpacing: AppSpace.sm,
                      children: [
                        for (final w in result.newWords)
                          ToySurface(
                            radius: AppRadius.sm,
                            borderWidth: AppBorder.thin,
                            depth: AppShadow.tiny,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 3,
                            ),
                            child: Text(w, style: display(AppText.title)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            if (args.coop) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.favorite_rounded,
                    size: 24,
                    color: AppColors.flame,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'Pamilya Stars: ${app.familyStars}',
                    style: display(AppText.large),
                  ),
                ],
              ),
              _storytime(word, result?.newBadge ?? false),
            ],
            ToyButton(
              color: AppColors.primary,
              onTap: () => goTo(context, '/words'),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(S.keepGoing, style: display(AppText.heading, height: 1.15)),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 28,
                    color: AppColors.foreground,
                  ),
                ],
              ),
            ),
            ToyButton(
              color: AppColors.card,
              onTap: () => goTo(context, '/games'),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.replay_rounded,
                    size: 26,
                    color: AppColors.foreground,
                  ),
                  const SizedBox(width: 8),
                  Text(S.playAgain, style: display(AppText.title, height: 1.15)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Questions the parent can ask after the game (family mode).
  Widget _storytime(String word, bool newBadge) {
    return ToySurface(
      color: AppColors.card,
      radius: AppRadius.xl,
      depth: AppShadow.small,
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.chat_bubble_rounded,
                size: 22,
                color: AppColors.teal,
              ),
              const SizedBox(width: 8),
              Text('Atong estoryahan', style: display(AppText.large, height: 1.2)),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            'Asa nimo nakita ang $word?',
            style: body(AppText.normal, weight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            word == 'iro'
                ? 'Unsa ang tunog sa iro?'
                : 'Unsa imong nahibaloan bahin sa $word?',
            style: body(AppText.normal, weight: FontWeight.w700),
          ),
          if (newBadge) ...[
            const SizedBox(height: AppSpace.md),
            PopIn(
              child: Row(
                children: [
                  const OutlinedStar(size: 24),
                  const SizedBox(width: 9),
                  Flexible(
                    child: Text(S.newBadge, style: display(AppText.large)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
