import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'toy_surface.dart';

/// A star with a navy outline.
class OutlinedStar extends StatelessWidget {
  const OutlinedStar({
    super.key,
    this.size = 23,
    this.color = AppColors.yellow,
  });
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.star_rounded, size: size + 4, color: AppColors.foreground),
          Icon(Icons.star_rounded, size: size, color: color),
        ],
      ),
    );
  }
}

/// The star counter. It "pops" (bounces) every time the number goes up.
class StarPill extends StatefulWidget {
  const StarPill({super.key, required this.count});
  final int count;

  @override
  State<StarPill> createState() => _StarPillState();
}

class _StarPillState extends State<StarPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );

  @override
  void didUpdateWidget(StarPill old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count && !MediaQuery.of(context).disableAnimations) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${widget.count} ka bitoon',
      child: AnimatedBuilder(
        animation: _pop,
        builder: (context, child) {
          // 1 -> 1.25 -> 1 (a quick bounce)
          final t = _pop.value;
          final scale = 1 + 0.25 * (1 - (2 * t - 1).abs());
          return Transform.scale(scale: scale, child: child);
        },
        child: ExcludeSemantics(
          child: ToySurface(
            radius: AppRadius.xl - 6,
            depth: AppShadow.small,
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const OutlinedStar(size: 22),
                const SizedBox(width: 7),
                Text('${widget.count}', style: display(AppText.title)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Uban sa Ginikanan" / "Bata mag-inusara" line with a heart.
class ModeChip extends StatelessWidget {
  const ModeChip({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.favorite_border, size: 15, color: AppColors.muted),
        const SizedBox(width: 7),
        Flexible(
          child: Text(text, style: body(13, color: AppColors.muted)),
        ),
      ],
    );
  }
}

/// A small round close (X) button used to remove a photo or a word.
/// The tap area is 48px, the visible circle is 30px.
class RemoveDot extends StatelessWidget {
  const RemoveDot({super.key, required this.onTap, required this.label});
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: AppSize.minTap,
          height: AppSize.minTap,
          child: Center(
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.pink,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.foreground,
                  width: AppBorder.normal,
                ),
              ),
              child: const Icon(
                Icons.close,
                size: 16,
                color: AppColors.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Streak counter: a flame and the number of days in a row.
class StreakPill extends StatelessWidget {
  const StreakPill({super.key, required this.days});
  final int days;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$days ka adlaw nga sunod-sunod',
      child: ExcludeSemantics(
        child: ToySurface(
          radius: AppRadius.pill,
          depth: AppShadow.small,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                size: 24,
                color: AppColors.flame,
              ),
              const SizedBox(width: 2),
              Text('$days', style: display(AppText.large)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A pill with a sliding thumb to choose between a few options.
class SegmentedPill extends StatelessWidget {
  const SegmentedPill({
    super.key,
    required this.labels,
    required this.icons,
    required this.selected,
    required this.onChanged,
  });
  final List<String> labels;
  final List<IconData> icons;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final n = labels.length;
    return ToySurface(
      radius: AppRadius.pill,
      depth: AppShadow.small,
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        height: AppSize.minTap,
        child: Stack(
          children: [
            AnimatedAlign(
              duration: AppMotion.normal,
              curve: AppMotion.springy,
              alignment: Alignment(-1 + 2 * selected / (n - 1), 0),
              child: FractionallySizedBox(
                widthFactor: 1 / n,
                heightFactor: 1,
                child: ToySurface(
                  color: AppColors.primary,
                  radius: AppRadius.pill,
                  depth: 0,
                  borderWidth: AppBorder.thin,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < n; i++)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == selected,
                      label: labels[i],
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(i),
                        child: ExcludeSemantics(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      icons[i],
                                      size: 20,
                                      color: AppColors.foreground,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      labels[i],
                                      maxLines: 1,
                                      softWrap: false,
                                      style: display(AppText.small),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A rounded progress bar that fills smoothly.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.teal,
    this.height = 18,
  });
  final double value; // 0..1
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      value: '${(value * 100).round()}%',
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: AppColors.foreground,
            width: AppBorder.normal,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
              duration: AppMotion.slow,
              curve: AppMotion.standard,
              builder: (context, v, _) => FractionallySizedBox(
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppGradients.gloss(color),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
