import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../strings.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'game_screen.dart';

// ============================================================
// GAMES SCREEN  ("Pili og dula")
// ============================================================
class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        // Fits the frame exactly (no scrolling at normal text size); any
        // leftover height goes to the spacer above the privacy note.
        return FitScaffold(
          gap: AppSpace.md,
          minHeight: 800,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Mascot(width: 112, shadow: true),
                const SizedBox(width: AppSpace.lg),
                Expanded(
                  child: SpeechBubble(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'Pili og dula',
                            style: display(AppText.title, height: 1.1),
                          ),
                        ),
                        Text(
                          'Unsa atong dulaon?',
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
              ],
            ),
            SelectionCard(
              color: AppColors.primary,
              icon: Icons.extension_rounded,
              title: 'Buhat og Pulong',
              // REVIEW: medium
              subtitle: 'Ihiusa ang mga silaba',
              onTap: () =>
                  goTo(context, '/game', arguments: const GameOptions()),
            ),
            SelectionCard(
              color: AppColors.teal,
              icon: Icons.hearing_rounded,
              title: 'Pangitaa ang Tingog',
              subtitle: 'Paminaw ug pilia',
              onTap: () => goTo(
                context,
                '/game',
                arguments: const GameOptions(listen: true),
              ),
            ),
            if (app.family) ...[
              SelectionCard(
                color: AppColors.yellow,
                icon: Icons.people_rounded,
                title: 'Pag-uban nga Dula',
                subtitle: 'Ikaw ug ako, mag-uban ta!',
                ribbon: 'Uban sa Ginikanan',
                onTap: () => goTo(
                  context,
                  '/game',
                  arguments: const GameOptions(coop: true),
                ),
              ),
              SelectionCard(
                color: AppColors.pink,
                icon: Icons.mic_rounded,
                title: 'Uban sa Ginikanan',
                subtitle: 'Ang ginikanan ang mouban',
                ribbon: 'Uban sa Ginikanan',
                onTap: () => goTo(
                  context,
                  '/game',
                  arguments: const GameOptions(coop: true, challenge: true),
                ),
              ),
            ] else
              // Solo mode: explain the missing games instead of hiding them.
              ToySurface(
                color: AppColors.accent,
                radius: AppRadius.xl,
                depth: AppShadow.small,
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.people_rounded,
                          size: 28,
                          color: AppColors.foreground,
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: Text(
                            S.familyGamesTitle,
                            style: display(AppText.large, height: 1.15),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Text(S.familyGamesBody, style: body(AppText.small)),
                    const SizedBox(height: AppSpace.md),
                    ToyButton(
                      color: AppColors.card,
                      radius: AppRadius.md,
                      depth: AppShadow.small,
                      onTap: () => app.setFamily(true),
                      child: Text(
                        S.turnOnFamily,
                        style: display(AppText.normal),
                      ),
                    ),
                  ],
                ),
              ),
            const Expanded(child: SizedBox.shrink()),
            const DeviceNote(),
          ],
        );
      },
    );
  }
}

/// A big game card: an icon disc, a title, a subtitle and a play arrow.
class SelectionCard extends StatelessWidget {
  const SelectionCard({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.ribbon,
  });
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? ribbon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$title. $subtitle',
      button: true,
      child: ExcludeSemantics(
        child: ToyButton(
          color: color,
          radius: AppRadius.xl + 4,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ribbon != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.sm),
                  child: ToySurface(
                    color: AppColors.card,
                    radius: AppRadius.pill,
                    borderWidth: AppBorder.thin,
                    depth: 0,
                    glossy: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.favorite_rounded,
                          size: 13,
                          color: AppColors.flame,
                        ),
                        const SizedBox(width: 4),
                        Text(ribbon!, style: body(AppText.caption)),
                      ],
                    ),
                  ),
                ),
              Row(
                children: [
                  ToySurface(
                    color: AppColors.card,
                    radius: AppRadius.pill,
                    depth: 0,
                    glossy: false,
                    constraints: const BoxConstraints.tightFor(
                      width: 58,
                      height: 58,
                    ),
                    child: Icon(icon, size: 32, color: AppColors.foreground),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: display(22, height: 1.1)),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: body(AppText.small, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  ToySurface(
                    color: AppColors.foreground,
                    radius: AppRadius.pill,
                    depth: 0,
                    glossy: false,
                    constraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 44,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      size: 30,
                      color: AppColors.card,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
