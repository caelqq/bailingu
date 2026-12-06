import 'package:flutter/material.dart';

import 'screens/add_word_screen.dart';
import 'screens/game_screen.dart';
import 'screens/games_screen.dart';
import 'screens/home_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/results_screen.dart';
import 'screens/words_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const BasahayApp());

/// The 4 screens of the bottom menu. Switching between them is instant.
const _tabRoutes = {'/', '/games', '/words', '/progress'};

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
      onGenerateRoute: (settings) {
        final args = settings.arguments;
        final Widget page = switch (settings.name) {
          '/games' => const GamesScreen(),
          '/game' => GameScreen(
            options: args is GameOptions ? args : const GameOptions(),
          ),
          '/results' => ResultsScreen(
            args: args is ResultsArgs ? args : const ResultsArgs(),
          ),
          '/words' => const WordsScreen(),
          '/add-word' => const AddWordScreen(),
          '/progress' => const ProgressScreen(),
          _ => const HomeScreen(),
        };
        // Tabs switch instantly (like the web app). Other pages fade and
        // slide up a little (unless the phone asks for reduced motion).
        if (_tabRoutes.contains(settings.name ?? '/')) {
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
