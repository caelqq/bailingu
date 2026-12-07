import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../services/demo.dart';
import 'fx.dart';
import 'mascot.dart';
import 'scenery.dart';
import 'toy_button.dart';
import 'toy_surface.dart';

// ============================================================
// NAVIGATION
// ============================================================

/// The four tabs of the bottom menu, in order.
const tabRoutes = ['/', '/games', '/words', '/progress'];

/// Which tab is showing. Switching tabs changes this number (no page change),
/// so the menu can animate its selection.
class AppNav {
  static final tab = ValueNotifier<int>(0);
}

/// Present when a screen is drawn inside the tab shell (the shell already
/// provides the background and the bottom menu).
class InShell extends InheritedWidget {
  const InShell({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<InShell>() != null;

  @override
  bool updateShouldNotify(InShell oldWidget) => false;
}

/// Go to another screen (used by back buttons, games and the map).
void goTo(BuildContext context, String route, {Object? arguments}) {
  final tab = tabRoutes.indexOf(route);
  if (tab >= 0 && arguments == null && InShell.of(context)) {
    AppNav.tab.value = tab; // same shell: just switch tab
    return;
  }
  Navigator.of(context).pushReplacementNamed(route, arguments: arguments);
}

// ============================================================
// SCREEN LAYOUT
// ============================================================

/// Keeps the app phone-sized and paints the forest behind it. On a wide
/// browser the phone sits in a rounded frame on a dark-forest backdrop with
/// the logo, instead of a flat empty page.
class PhoneShell extends StatelessWidget {
  const PhoneShell({
    super.key,
    required this.child,
    this.scene = SceneKind.soft,
  });
  final Widget child;
  final SceneKind scene;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final forced = kShots ? debugPhoneWidth.value : null;
    if (forced != null) {
      // Screenshot test: a phone of exactly this width, centered.
      return Scaffold(
        backgroundColor: AppColors.forestNight,
        body: Align(
          child: SizedBox(
            width: forced,
            height: size.height,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: Size(forced, size.height),
                textScaler: TextScaler.linear(debugTextScale.value),
              ),
              child: ColoredBox(
                color: AppColors.background,
                child: Stack(
                  children: [
                    Positioned.fill(child: SceneBackground(kind: scene)),
                    SafeArea(child: child),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    final wide = size.width > AppSize.phoneMaxWidth + 40;
    final inner = Stack(
      children: [
        Positioned.fill(child: SceneBackground(kind: scene)),
        SafeArea(child: child),
      ],
    );
    if (!wide) {
      return Scaffold(backgroundColor: AppColors.background, body: inner);
    }
    final tall = size.height > 640;
    return Scaffold(
      backgroundColor: AppColors.forestNight,
      body: Stack(
        children: [
          const Positioned.fill(child: SceneBackground(kind: SceneKind.night)),
          if (size.width > 820)
            Positioned(
              top: 28,
              left: 36,
              child: Row(
                children: [
                  const BrandLogo(size: 58),
                  const SizedBox(width: AppSpace.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Basahay',
                        style: display(AppText.display, color: Colors.white),
                      ),
                      Text(
                        // REVIEW: "Let's read, let's join together"
                        'Basahon nato, hiusa nato!',
                        style: body(
                          AppText.small,
                          color: const Color(0xFFBFE9C9),
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Align(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: tall ? 18 : 0),
              child: SizedBox(
                width: AppSize.phoneMaxWidth,
                child: ToySurface(
                  radius: tall ? 38 : 0,
                  depth: 0,
                  glossy: false,
                  color: AppColors.background,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(tall ? 35 : 0),
                    child: inner,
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

/// Standard screen: scrollable column with even spacing. Items arrive one
/// after another (staggered). Inside the tab shell it leaves room for the
/// floating menu. `overlay` is drawn on top (used for the confetti).
class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({
    super.key,
    required this.children,
    this.gap = 22,
    this.overlay,
    this.scene = SceneKind.soft,
    this.controller,
  });
  final List<Widget> children;
  final double gap;
  final Widget? overlay;
  final SceneKind scene;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final inShell = InShell.of(context);
    final body = Stack(
      children: [
        SingleChildScrollView(
          controller: controller,
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            AppSpace.screenX,
            18,
            AppSpace.screenX,
            inShell ? AppSize.navClearance : AppSpace.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                Entrance(
                  key: children[i].key,
                  index: i,
                  child: children[i],
                ),
              ],
            ],
          ),
        ),
        if (overlay != null) Positioned.fill(child: IgnorePointer(child: overlay!)),
      ],
    );
    return inShell ? body : PhoneShell(scene: scene, child: body);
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
        Mascot(width: 120, mood: mood),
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
