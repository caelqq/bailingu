import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

// ============================================================
// DESIGN TOKENS
// Every color, spacing, radius, border, shadow, text size and animation
// number lives here. Screens should use these names, not raw numbers,
// so changing the look of the whole app means editing ONE file.
// ============================================================

/// Colors (copied from src/styles.css of the React app).
class AppColors {
  static const background = Color(0xFFFFFAE6); // cream
  static const foreground = Color(0xFF1C274D); // navy: borders + text
  static const primary = Color(0xFFFF873A); // orange
  static const secondary = Color(0xFFF2EADA); // soft sand
  static const muted = Color(0xFF454D68); // quiet text (7.9:1 on cream)
  static const card = Color(0xFFFFFFFF);
  static const accent = Color(0xFF97E3CD); // mint
  static const teal = Color(0xFF07AB98);
  static const yellow = Color(0xFFFFD436);
  static const pink = Color(0xFFFF998A);
  static const green = Color(0xFFBDDDA7); // map green
  static const page = Color(0xFFF5F0E3); // outside the phone on a desktop

  /// Soft "oops" background (gentle, never a harsh red).
  static const blush = Color(0xFFFFCAB8);
  static const blushDeep = Color(0xFFFFC5B3);

  /// Faint decorations on the green map.
  static const mapDecor = Color(0xFF8DA68C);
  static const hint = Color(0x80454D68); // placeholder text

  // ---- Scenery ("Philippine forest at golden hour") ----
  static const skyTop = Color(0xFFFFE9A8); // warm gold
  static const skyMid = Color(0xFFFFF4D6);
  static const skyLow = Color(0xFFE4F3D2);
  static const hillFar = Color(0xFFCFE8B8);
  static const hillMid = Color(0xFFA9D68E);
  static const hillNear = Color(0xFF7FC27A);
  static const leafDark = Color(0xFF2F8F6B);
  static const forestDeep = Color(0xFF1E5A4A); // desktop backdrop
  static const forestNight = Color(0xFF123A33);
  static const trunk = Color(0xFF9A5B33);
  static const sun = Color(0xFFFFD25A);
  static const flame = Color(0xFFFF6B2C);
  static const wood = Color(0xFFE9A85B);
  static const woodDark = Color(0xFFB9763A);
}

/// Gradients used by glossy toy parts.
class AppGradients {
  /// A soft top-light gradient for any base color (glossy toy look).
  static LinearGradient gloss(Color base) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color.lerp(base, const Color(0xFFFFFFFF), 0.28)!,
      base,
      Color.lerp(base, const Color(0xFF000000), 0.07)!,
    ],
    stops: const [0, 0.45, 1],
  );

  static const sky = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.skyTop, AppColors.skyMid, AppColors.skyLow],
    stops: [0, 0.45, 1],
  );

  static const forest = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.forestDeep, AppColors.forestNight],
  );
}

/// Spacing scale: 4 / 8 / 12 / 16 / 24 / 32 (+ two layout numbers).
class AppSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  /// Left/right margin of every screen.
  static const screenX = 22.0;

  /// Gap between items of a list (cards in a grid, etc).
  static const gridGap = 17.0;
}

/// Corner radii.
class AppRadius {
  static const sm = 14.0; // small chips
  static const md = 20.0; // small buttons
  static const lg = 26.0; // inputs, tiles
  static const xl = 30.0; // cards, big buttons
  static const xxl = 42.0; // the map
  static const pill = 999.0;
}

/// Border thickness.
class AppBorder {
  static const thin = 2.0;
  static const normal = 3.0;
}

/// The hard "toy" shadow: no blur, straight down.
class AppShadow {
  static const tiny = 3.0;
  static const small = 4.0;
  static const medium = 5.0;
  static const normal = 6.0;

  static List<BoxShadow> hard([double depth = normal]) => [
    BoxShadow(
      color: AppColors.foreground,
      offset: Offset(0, depth),
      blurRadius: 0,
    ),
  ];
}

/// Text sizes.
class AppText {
  static const caption = 12.0;
  static const small = 14.0;
  static const normal = 16.0;
  static const large = 20.0;
  static const title = 24.0;
  static const heading = 29.0;
  static const display = 36.0;
  static const hero = 44.0;
}

/// Tap targets: never smaller than this (accessibility).
class AppSize {
  static const minTap = 48.0;
  static const iconButton = 56.0;
  static const phoneMaxWidth = 430.0;
  /// The web phone frame: one constant size (logical px).
  static const frameWidth = 390.0;
  static const frameHeight = 844.0;
  static const maxTextScale = 1.3;

  /// Space at the bottom of tab screens so content clears the floating menu.
  static const navClearance = 116.0;
}

/// Animation lengths and curves. Keep everything under ~500 ms.
class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 350);
  static const page = Duration(milliseconds: 280);

  static const entrance = Duration(milliseconds: 420);
  static const stagger = Duration(milliseconds: 70);

  static const standard = Curves.easeOutCubic;
  static const springy = Curves.easeOutBack;
}
