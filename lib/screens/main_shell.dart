import 'package:flutter/material.dart';

import '../widgets/widgets.dart';
import 'games_screen.dart';
import 'home_screen.dart';
import 'progress_screen.dart';
import 'words_screen.dart';

/// Holds the four tab screens and the floating menu. Switching tabs is
/// instant; only the menu's selection animates. Each tab is built the first
/// time it is opened and then kept (so its entrance animation plays once and
/// the scenery behind is never rebuilt). Hidden tabs do not animate.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _builders = <Widget Function()>[
    HomeScreen.new,
    GamesScreen.new,
    WordsScreen.new,
    ProgressScreen.new,
  ];
  final List<Widget?> _pages = List.filled(4, null);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppNav.tab,
      builder: (context, tab, _) {
        _pages[tab] ??= _builders[tab]();
        return PhoneShell(
          // the home tab gets the full golden-hour scenery
          scene: tab == 0 ? SceneKind.full : SceneKind.soft,
          child: InShell(
            child: Stack(
              children: [
                Positioned.fill(
                  child: IndexedStack(
                    index: tab,
                    sizing: StackFit.expand,
                    children: [
                      for (var i = 0; i < 4; i++)
                        TickerMode(
                          enabled: i == tab,
                          child: _pages[i] ?? const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: FloatingNav(current: tab),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
