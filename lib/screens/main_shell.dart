import 'package:flutter/material.dart';

import '../widgets/widgets.dart';
import 'games_screen.dart';
import 'home_screen.dart';
import 'progress_screen.dart';
import 'words_screen.dart';

/// Holds the four tab screens and the floating menu. Switching tabs is
/// instant; only the menu's selection animates.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppNav.tab,
      builder: (context, tab, _) {
        const pages = <Widget>[
          HomeScreen(),
          GamesScreen(),
          WordsScreen(),
          ProgressScreen(),
        ];
        return PhoneShell(
          // the home tab gets the full golden-hour scenery
          scene: tab == 0 ? SceneKind.full : SceneKind.soft,
          child: InShell(
            child: Stack(
              children: [
                // The key makes each tab replay its entrance animation.
                Positioned.fill(
                  child: KeyedSubtree(key: ValueKey(tab), child: pages[tab]),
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
