import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/word.dart';
import '../services/app_state.dart';
import '../strings.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

// ============================================================
// PROGRESS SCREEN  -- the parent dashboard. Every number is real.
// ============================================================
const _days = ['Lun', 'Mar', 'Miy', 'Huw', 'Biy', 'Sab', 'Dom'];

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final now = DateTime.now();
        final week = app.sessions
            .where((s) => now.difference(s.at).inDays < 7)
            .toList();
        final together = week.where((s) => s.coop).length;
        final hard = app.struggles.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final strong = app.strongSyllables.take(8).toList();
        final perDay = app.gamesPerDay();

        return ScreenScaffold(
          gap: AppSpace.lg,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          S.progressTitle,
                          style: display(AppText.display, height: 1.05),
                        ),
                      ),
                      // REVIEW: medium: English 'Dashboard'
                      const ModeChip(text: 'Dashboard sa Ginikanan'),
                    ],
                  ),
                ),
                const Mascot(width: 88, mood: MascotMood.happy),
              ],
            ),
            _streakCard(),
            ToyCard(
              radius: AppRadius.xl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(S.weekGames, style: display(AppText.large)),
                      ),
                      Text(
                        '${week.length}',
                        style: display(
                          AppText.display,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.md),
                  WeekChart(values: perDay),
                  if (week.isEmpty) ...[
                    const SizedBox(height: AppSpace.sm),
                    Text(
                      S.weekEmpty,
                      style: body(
                        AppText.small,
                        color: AppColors.muted,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: StatCard(
                    color: AppColors.yellow,
                    icon: Icons.star_rounded,
                    title: 'Mga Bitoon',
                    value: '${app.stars}',
                  ),
                ),
                const SizedBox(width: AppSpace.gridGap),
                Expanded(
                  child: StatCard(
                    color: AppColors.accent,
                    icon: Icons.auto_stories_rounded,
                    title: 'Pulong nakolekta',
                    value: '${app.unlockedCount}/${kWords.length}',
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: StatCard(
                    color: AppColors.blushDeep,
                    icon: Icons.extension_rounded,
                    title: 'Pulong nabuhat',
                    value: '${app.built.length}',
                  ),
                ),
                const SizedBox(width: AppSpace.gridGap),
                Expanded(
                  child: StatCard(
                    color: AppColors.green,
                    icon: Icons.people_rounded,
                    title: 'Pag-uban karong semana',
                    value: '$together',
                  ),
                ),
              ],
            ),
            _syllableCard(
              title: S.strongSyllables,
              icon: Icons.thumb_up_rounded,
              color: AppColors.accent,
              chips: strong,
              empty: S.strongEmpty,
            ),
            _syllableCard(
              title: S.hardSyllables,
              icon: Icons.fitness_center_rounded,
              color: AppColors.pink,
              chips: hard.take(8).map((e) => e.key).toList(),
              counts: {for (final e in hard.take(8)) e.key: e.value},
              empty: S.hardEmpty,
            ),
            _stickers(),
            const DeviceNote(),
          ],
        );
      },
    );
  }

  Widget _streakCard() {
    final n = app.streak;
    return ToySurface(
      color: AppColors.yellow,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Row(
        children: [
          ToySurface(
            color: AppColors.card,
            radius: AppRadius.pill,
            depth: 0,
            constraints: const BoxConstraints.tightFor(width: 72, height: 72),
            child: Icon(
              Icons.local_fire_department_rounded,
              size: 46,
              color: n > 0 ? AppColors.flame : AppColors.muted,
            ),
          ),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: n > 0
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$n', style: display(AppText.hero, height: 1)),
                      Text(S.streakDays, style: display(AppText.normal)),
                    ],
                  )
                : Text(
                    S.streakStart,
                    style: display(AppText.large, height: 1.2),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _syllableCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<String> chips,
    required String empty,
    Map<String, int>? counts,
  }) {
    return ToyCard(
      radius: AppRadius.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 24, color: AppColors.foreground),
              const SizedBox(width: AppSpace.sm),
              Text(title, style: display(AppText.large)),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          if (chips.isEmpty)
            Text(
              empty,
              style: body(
                AppText.small,
                color: AppColors.muted,
                weight: FontWeight.w700,
              ),
            )
          else
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [
                for (final c in chips)
                  ToySurface(
                    color: color,
                    radius: AppRadius.sm,
                    borderWidth: AppBorder.thin,
                    depth: AppShadow.tiny,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(c, style: display(AppText.title)),
                        if (counts != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            '×${counts[c]}',
                            style: body(
                              AppText.caption,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _stickers() {
    const names = [S.sticker1, S.sticker2, S.sticker3];
    const icons = [
      Icons.star_rounded,
      Icons.extension_rounded,
      Icons.emoji_events_rounded,
    ];
    final got = stickersUnlocked(app.familyStars);
    return ToyCard(
      radius: AppRadius.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.favorite_rounded,
                size: 24,
                color: AppColors.flame,
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  // REVIEW: medium: English 'Stars'
                  'Pamilya Stars · ${app.familyStars}',
                  style: display(AppText.large),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: AppSpace.md),
                Expanded(
                  child: _Sticker(
                    unlocked: i < got,
                    icon: icons[i],
                    name: names[i],
                    need: (i + 1) * 3,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Seven bars: games played each day this week. Today is orange.
class WeekChart extends StatelessWidget {
  const WeekChart({super.key, required this.values});
  final List<int> values; // oldest first, today last

  @override
  Widget build(BuildContext context) {
    final top = math.max(1, values.reduce(math.max));
    final today = DateTime.now();
    const barArea = 110.0;
    final scaler = MediaQuery.textScalerOf(context);
    // Room for one text line, measured with the current text scale.
    final valueH = scaler.scale(AppText.normal) * 1.7;
    final dayH = scaler.scale(AppText.caption) * 1.7;
    return Semantics(
      label: 'Dula matag adlaw: ${values.join(', ')}',
      child: ExcludeSemantics(
        child: SizedBox(
          height: valueH + 2 + barArea + 6 + dayH,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: _bar(
                    values[i],
                    top,
                    barArea,
                    i == values.length - 1,
                    _days[today.subtract(Duration(days: 6 - i)).weekday - 1],
                    valueH,
                    dayH,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(
    int v,
    int top,
    double area,
    bool isToday,
    String label,
    double valueH,
    double dayH,
  ) {
    final h = v == 0 ? 8.0 : 14 + (area - 14) * v / top;
    return Column(
      children: [
        SizedBox(
          height: valueH,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                v == 0 ? '' : '$v',
                maxLines: 1,
                softWrap: false,
                style: display(AppText.normal, color: AppColors.muted),
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: area,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: h),
              duration: AppMotion.entrance,
              curve: AppMotion.springy,
              builder: (context, height, _) => Container(
                width: 26,
                height: height.clamp(0.0, area),
                decoration: BoxDecoration(
                  gradient: AppGradients.gloss(
                    v == 0
                        ? AppColors.secondary
                        : isToday
                        ? AppColors.primary
                        : AppColors.teal,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: v == 0
                        ? AppColors.foreground.withValues(alpha: 0.2)
                        : AppColors.foreground,
                    width: AppBorder.thin,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: dayH,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: body(
                  AppText.caption,
                  color: isToday ? AppColors.foreground : AppColors.muted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.value,
  });
  final Color color;
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ToyCard(
      color: color,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToySurface(
            color: AppColors.card,
            radius: AppRadius.pill,
            depth: 0,
            borderWidth: AppBorder.thin,
            glossy: false,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            child: Icon(icon, size: 24, color: AppColors.foreground),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(value, style: display(AppText.display + 4, height: 1.05)),
          Text(
            title,
            style: body(
              AppText.small,
              weight: FontWeight.w700,
            ).copyWith(height: 1.2),
          ),
        ],
      ),
    );
  }
}

class _Sticker extends StatelessWidget {
  const _Sticker({
    required this.unlocked,
    required this.icon,
    required this.name,
    required this.need,
  });
  final bool unlocked;
  final IconData icon;
  final String name;
  final int need;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: unlocked ? name : '$name, naka-lock',
      child: ExcludeSemantics(
        child: Column(
          children: [
            ToySurface(
              color: unlocked ? AppColors.yellow : AppColors.secondary,
              radius: AppRadius.pill,
              depth: unlocked ? AppShadow.small : 0,
              borderWidth: AppBorder.thin,
              constraints: const BoxConstraints.tightFor(width: 64, height: 64),
              child: Icon(
                unlocked ? icon : Icons.lock_rounded,
                size: unlocked ? 34 : 24,
                color: unlocked ? AppColors.foreground : AppColors.muted,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              textAlign: TextAlign.center,
              style: body(
                AppText.caption,
                color: unlocked ? AppColors.foreground : AppColors.muted,
              ),
            ),
            if (!unlocked)
              Text(
                '$need ★',
                style: body(
                  AppText.caption,
                  color: AppColors.muted,
                  weight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
