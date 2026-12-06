import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'mascot.dart';
import 'toy_button.dart';

// ============================================================
// NAVIGATION HELPER
// ============================================================

/// Go to another screen (used by the bottom menu, back buttons and games).
void goTo(BuildContext context, String route, {Object? arguments}) {
  if (arguments == null && ModalRoute.of(context)?.settings.name == route) {
    return;
  }
  Navigator.of(context).pushReplacementNamed(route, arguments: arguments);
}

// ============================================================
// SCREEN LAYOUT
// ============================================================

/// Keeps the app phone-sized. On a wide browser the phone sits centered on a
/// soft green polka-dot background instead of a flat empty page.
class PhoneShell extends StatelessWidget {
  const PhoneShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final wide = width > AppSize.phoneMaxWidth;
    final phone = ColoredBox(
      color: AppColors.background,
      child: SafeArea(child: child),
    );
    return Scaffold(
      backgroundColor: AppColors.page,
      body: Stack(
        children: [
          if (wide)
            const Positioned.fill(child: CustomPaint(painter: _BackdropPainter())),
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: wide ? AppSize.phoneMaxWidth : width,
              height: double.infinity,
              child: wide
                  ? DecoratedBox(
                      decoration: const BoxDecoration(
                        border: Border.symmetric(
                          vertical: BorderSide(
                            color: AppColors.foreground,
                            width: AppBorder.normal,
                          ),
                        ),
                      ),
                      child: phone,
                    )
                  : phone,
            ),
          ),
        ],
      ),
    );
  }
}

/// Soft green background with little dots and stars (desktop only).
class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.green.withValues(alpha: 0.55),
    );
    final dot = Paint()..color = AppColors.card.withValues(alpha: 0.55);
    final star = Paint()..color = AppColors.yellow.withValues(alpha: 0.7);
    const step = 56.0;
    var row = 0;
    for (double y = 20; y < size.height + step; y += step, row++) {
      final shift = row.isEven ? 0.0 : step / 2;
      for (double x = 20 + shift; x < size.width + step; x += step) {
        final isStar = ((x ~/ step) + row) % 7 == 0;
        if (isStar) {
          canvas.drawCircle(Offset(x, y), 7, star);
        } else {
          canvas.drawCircle(Offset(x, y), 3.5, dot);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Standard screen: scrollable column with even spacing and an optional bottom menu.
/// `overlay` is drawn on top of everything (used for the confetti).
class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({
    super.key,
    required this.children,
    this.gap = 22,
    this.bottomNav = false,
    this.overlay,
  });
  final List<Widget> children;
  final double gap;
  final bool bottomNav;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    return PhoneShell(
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.screenX,
                    18,
                    AppSpace.screenX,
                    AppSpace.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < children.length; i++) ...[
                        if (i > 0) SizedBox(height: gap),
                        children[i],
                      ],
                    ],
                  ),
                ),
              ),
              if (bottomNav) const BottomNav(),
            ],
          ),
          if (overlay != null)
            Positioned.fill(child: IgnorePointer(child: overlay!)),
        ],
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.backRoute,
    this.end,
  });
  final String title;
  final String? backRoute;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    // minHeight (not a fixed height) so a long title or big text size grows
    // the header instead of overflowing.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 68),
      child: Row(
        children: [
          if (backRoute != null) ...[
            ToyButton(
              circle: true,
              size: AppSize.iconButton,
              semanticLabel: 'Balik',
              onTap: () => goTo(context, backRoute!),
              child: const Icon(
                Icons.arrow_back,
                size: 26,
                color: AppColors.foreground,
              ),
            ),
            const SizedBox(width: 15),
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: display(AppText.heading, height: 1.1)),
            ),
          ),
          ?end,
        ],
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, 'Panaw', '/'),
      (Icons.sports_esports_outlined, 'Dula', '/games'),
      (Icons.menu_book_outlined, 'Pulong', '/words'),
      (Icons.bar_chart_rounded, 'Progreso', '/progress'),
    ];
    final current = ModalRoute.of(context)?.settings.name ?? '/';
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.screenX,
        0,
        AppSpace.screenX,
        18,
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Semantics(
                button: true,
                selected: current == item.$3,
                label: item.$2,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => goTo(context, item.$3),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSize.iconButton,
                    ),
                    child: ExcludeSemantics(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.$1, size: 24, color: AppColors.foreground),
                          const SizedBox(height: AppSpace.xs),
                          Text(item.$2, style: body(AppText.caption)),
                        ],
                      ),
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

class DeviceNote extends StatelessWidget {
  const DeviceNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline, size: 14, color: AppColors.muted),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Tanan datos naa ra sa device.',
              style: body(
                AppText.caption,
                color: AppColors.muted,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// FRIENDLY STATES (empty / error / loading)
// ============================================================

/// A calm message with the tarsier. Use it instead of a blank screen or raw
/// error text. Pass [actionLabel] + [onAction] for a "try again" button.
class StatusPanel extends StatelessWidget {
  const StatusPanel({
    super.key,
    required this.message,
    this.mood = MascotMood.thinking,
    this.actionLabel,
    this.onAction,
  });
  final String message;
  final MascotMood mood;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Mascot(width: 96, height: 76, mood: mood),
        const SizedBox(height: AppSpace.md),
        Text(
          message,
          textAlign: TextAlign.center,
          style: display(AppText.large, height: 1.2),
        ),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: AppSpace.lg),
          ToyButton(
            color: AppColors.primary,
            onTap: onAction,
            child: Text(actionLabel!, style: display(AppText.large)),
          ),
        ],
      ],
    );
  }
}

/// A round, toy-colored loading spinner.
class ToyLoading extends StatelessWidget {
  const ToyLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 44,
        height: 44,
        child: CircularProgressIndicator(
          strokeWidth: 6,
          color: AppColors.teal,
          backgroundColor: AppColors.secondary,
          semanticsLabel: 'Naghulat...',
        ),
      ),
    );
  }
}
