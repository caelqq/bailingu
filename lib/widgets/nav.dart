import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'layout.dart';
import 'toy_surface.dart';

/// The floating pill menu at the bottom. The selected tab grows into an
/// orange capsule with its name.
class FloatingNav extends StatelessWidget {
  const FloatingNav({super.key, required this.current});
  final int current;

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Agi'),
    (Icons.extension_outlined, Icons.extension_rounded, 'Dula'),
    (Icons.menu_book_outlined, Icons.menu_book_rounded, 'Pulong'),
    // REVIEW: medium: Spanish loan
    (Icons.insights_outlined, Icons.insights_rounded, 'Progreso'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        0,
        AppSpace.lg,
        AppSpace.lg,
      ),
      child: ToySurface(
        radius: AppRadius.pill,
        depth: AppShadow.medium,
        padding: const EdgeInsets.all(AppSpace.xs + 2),
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                flex: i == current ? 5 : 3,
                child: _NavItem(
                  icon: i == current ? _items[i].$2 : _items[i].$1,
                  label: _items[i].$3,
                  selected: i == current,
                  onTap: () {
                    if (i != current) {
                      HapticFeedback.selectionClick();
                      goTo(context, tabRoutes[i]);
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.normal,
          curve: AppMotion.standard,
          height: AppSize.minTap + 2,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            gradient: selected ? AppGradients.gloss(AppColors.primary) : null,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: selected
                ? Border.all(color: AppColors.foreground, width: AppBorder.thin)
                : null,
          ),
          child: ExcludeSemantics(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 25, color: AppColors.foreground),
                    if (selected) ...[
                      const SizedBox(width: AppSpace.xs),
                      Text(label, style: display(AppText.normal)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
