import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'toy_surface.dart';

/// A star with a navy outline.
class OutlinedStar extends StatelessWidget {
  const OutlinedStar({super.key, this.size = 23});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.star_rounded, size: size + 4, color: AppColors.foreground),
          Icon(Icons.star_rounded, size: size, color: AppColors.yellow),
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
          child: Text(
            text,
            style: body(13, color: AppColors.muted),
          ),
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
