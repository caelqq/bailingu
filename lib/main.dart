import 'package:flutter/material.dart';

import 'screens/add_word_screen.dart';
import 'screens/game_screen.dart';
import 'screens/main_shell.dart';
import 'screens/results_screen.dart';
import 'widgets/layout.dart';
import 'services/app_state.dart';
import 'services/demo.dart';
import 'services/perf.dart';
import 'services/settings.dart';
import 'strings.dart';
import 'theme/app_theme.dart';
import 'widgets/widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  PerfMonitor.start();
  // If a widget ever breaks, show a calm message, never red error text.
  ErrorWidget.builder = (details) => const Material(
    color: AppColors.background,
    child: Center(child: StatusPanel(message: S.oops)),
  );
  runApp(const BasahayApp());
}

/// The 4 screens of the bottom menu. Switching between them is instant.

class BasahayApp extends StatelessWidget {
  const BasahayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Basahay',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // Text can grow with the phone's setting, but not so much that it breaks.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              maxScaleFactor: AppSize.maxTextScale,
            ),
          ),
          child: child!,
        );
      },
      initialRoute: '/',
      // A page that does not exist: friendly screen with a way home.
      onUnknownRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (context) => PhoneShell(
          child: Center(
            child: StatusPanel(
              message: S.pageMissing,
              actionLabel: S.goHome,
              onAction: () => goTo(context, '/'),
            ),
          ),
        ),
      ),
      onGenerateRoute: (settings) {
        var name = settings.name ?? '/';
        var args = settings.arguments;
        if (kShots) {
          // Test links for screenshots, e.g. /game?coop=1&fill=1
          final uri = Uri.parse(name);
          name = uri.path.isEmpty ? '/' : uri.path;
          final q = uri.queryParameters;
          if (q['demo'] == '1') seedDemo();
          if (q['solo'] == '1') app.family = false;
          if (q['light'] == '1') AppSettings.lightPref.value = true;
          debugPhoneWidth.value = double.tryParse(q['w'] ?? '');
          debugTextScale.value = double.tryParse(q['ts'] ?? '') ?? 1;
          if (name == '/game') {
            args = GameOptions(
              coop: q['coop'] == '1',
              listen: q['listen'] == '1',
              demoFill: q['fill'] == '1',
              demoWord: q['word'],
            );
          } else if (name == '/results') {
            args = ResultsArgs(
              coop: q['coop'] == '1',
              word: 'iro',
              result: GameResult(
                starsEarned: 3,
                newWords: (q['new'] ?? '').isEmpty ? [] : q['new']!.split(','),
                newBadge: q['badge'] == '1',
              ),
            );
          }
        }
        final tab = tabRoutes.indexOf(name);
        if (tab >= 0) AppNav.tab.value = tab; // which tab the shell opens on
        final Widget? page = switch (name) {
          '/game' => GameScreen(
            options: args is GameOptions ? args : const GameOptions(),
          ),
          '/results' => ResultsScreen(
            args: args is ResultsArgs ? args : const ResultsArgs(),
          ),
          '/add-word' => const AddWordScreen(),
          _ when tab >= 0 => const MainShell(),
          _ => null,
        };
        if (page == null) return null; // -> onUnknownRoute
        // Tabs switch instantly (like the web app). Other pages fade and
        // slide up a little (unless the phone asks for reduced motion).
        if (tab >= 0) {
          return PageRouteBuilder(
            settings: settings,
            pageBuilder: (context, a, b) => page,
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          );
        }
        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (context, a, b) => page,
          transitionDuration: AppMotion.page,
          reverseTransitionDuration: AppMotion.page,
          transitionsBuilder: (context, animation, secondary, child) {
            if (MediaQuery.of(context).disableAnimations) return child;
            final curved = CurvedAnimation(
              parent: animation,
              curve: AppMotion.standard,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
      },
    );
  }
}
