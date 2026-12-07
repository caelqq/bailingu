import 'package:flutter/foundation.dart' show kIsWeb;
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

/// One screen's background (forest scenery) and safe area. The phone-shaped
/// frame itself is [AppFrame], applied once for the whole app in main.dart,
/// so no screen can change its size.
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
    // StackFit.expand is the fix for the empty strip at the bottom: the
    // Scaffold hands its body LOOSE constraints, so a plain Stack was only as
    // tall as its content and the scenery stopped there.
    final inner = Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: SceneBackground(kind: scene)),
        SafeArea(child: child),
      ],
    );
    if (kShots) {
      // Screenshot test: text size from the test link (e.g. ?ts=1.3).
      return ValueListenableBuilder<double>(
        valueListenable: debugTextScale,
        builder: (context, ts, _) => Scaffold(
          backgroundColor: AppColors.background,
          body: MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(ts)),
            child: inner,
          ),
        ),
      );
    }
    return Scaffold(backgroundColor: AppColors.background, body: inner);
  }
}

/// The phone-shaped frame on the web. It has ONE constant size
/// ([AppSize.frameWidth] x [AppSize.frameHeight]) and is centered. Only when
/// the browser window is smaller is the whole frame scaled down, uniformly.
/// Nothing inside (screen, dialog, keyboard, scrollbar, text size) can change
/// it: the app sees a fixed-size screen with no insets.
/// On a real phone (not web) the app simply fills the screen.
class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;
    final media = MediaQuery.of(context);
    final win = media.size;
    final scale = [
      1.0,
      win.width / AppSize.frameWidth,
      win.height / AppSize.frameHeight,
    ].reduce((a, b) => a < b ? a : b);
    final fixed = media.copyWith(
      size: const Size(AppSize.frameWidth, AppSize.frameHeight),
      padding: EdgeInsets.zero,
      viewPadding: EdgeInsets.zero,
      viewInsets: EdgeInsets.zero,
      systemGestureInsets: EdgeInsets.zero,
    );
    final phone = SizedBox(
      width: AppSize.frameWidth,
      height: AppSize.frameHeight,
      child: MediaQuery(
        data: fixed,
        child: ToySurface(
          radius: 38,
          depth: 0,
          glossy: false,
          color: AppColors.background,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(35),
            child: child,
          ),
        ),
      ),
    );
    final showBrand = win.width > 820;
    return Material(
      color: AppColors.forestNight,
      child: Stack(
        children: [
          const Positioned.fill(child: SceneBackground(kind: SceneKind.night)),
          if (showBrand)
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
                        'Bailingu',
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
          Center(
            child: SizedBox(
              width: AppSize.frameWidth * scale,
              height: AppSize.frameHeight * scale,
              child: FittedBox(fit: BoxFit.contain, child: phone),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gives its child EXACTLY the height of the frame (no scrolling), so the
/// child can use Expanded to spread its content. [minHeight] is the
/// least height the content needs at normal text size. Only when the text is
/// enlarged (minHeight x text scale is more than the frame) does it become a
/// scroll view, as a safety net.
class FitBox extends StatelessWidget {
  const FitBox({super.key, required this.minHeight, required this.child});
  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ts = MediaQuery.textScalerOf(context).scale(1.0);
    return LayoutBuilder(
      builder: (context, box) {
        final avail = box.maxHeight;
        final need = minHeight * ts;
        if (need <= avail) return SizedBox(height: avail, child: child);
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: SizedBox(height: need, child: child),
        );
      },
    );
  }
}

/// Like [ScreenScaffold], but the children fill the frame height exactly
/// (use Expanded among them). Nothing scrolls at normal text size.
class FitScaffold extends StatelessWidget {
  const FitScaffold({
    super.key,
    required this.children,
    this.gap = 12,
    this.minHeight = 640,
    this.overlay,
    this.popup,
    this.scene = SceneKind.soft,
  });
  final List<Widget> children;
  final double gap;
  final double minHeight;
  final Widget? overlay;

  /// A pop-up layer drawn above everything, INSIDE the frame (it receives taps).
  final Widget? popup;
  final SceneKind scene;

  Widget _enter(int i, Widget w) {
    if (w is Flexible) {
      return Flexible(
        key: w.key,
        flex: w.flex,
        fit: w.fit,
        child: Entrance(index: i, child: w.child),
      );
    }
    return Entrance(key: w.key, index: i, child: w);
  }

  @override
  Widget build(BuildContext context) {
    final inShell = InShell.of(context);
    final body = Stack(
      fit: StackFit.expand,
      children: [
        FitBox(
          minHeight: minHeight,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.screenX,
              14,
              AppSpace.screenX,
              inShell ? AppSize.navClearance : AppSpace.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                for (var i = 0; i < children.length; i++) _enter(i, children[i]),
              ],
            ),
          ),
        ),
        if (overlay != null) Positioned.fill(child: IgnorePointer(child: overlay!)),
        if (popup != null) Positioned.fill(child: popup!),
      ],
    );
    return inShell ? body : PhoneShell(scene: scene, child: body);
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
      fit: StackFit.expand,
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
              // REVIEW: medium: English 'device'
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
