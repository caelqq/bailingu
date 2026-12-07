import 'package:flutter/material.dart';
import 'tokens.dart';

export 'tokens.dart';

/// Headline font (Baloo 2, bundled in assets/fonts, so nothing is downloaded).
TextStyle display(
  double size, {
  Color color = AppColors.foreground,
  double? height,
}) => TextStyle(
  fontFamily: 'Baloo2',
  fontSize: size,
  fontWeight: FontWeight.w800,
  fontVariations: const [FontVariation('wght', 800)],
  color: color,
  height: height,
);

/// Body font (Nunito, bundled).
TextStyle body(
  double size, {
  Color color = AppColors.foreground,
  FontWeight weight = FontWeight.w800,
}) => TextStyle(
  fontFamily: 'Nunito',
  fontSize: size,
  fontWeight: weight,
  fontVariations: [FontVariation('wght', weight.value.toDouble())],
  color: color,
);

/// The app-wide Material theme, so nothing falls back to default blue/purple.
ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    onPrimary: AppColors.foreground,
    secondary: AppColors.teal,
    surface: AppColors.background,
    onSurface: AppColors.foreground,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.teal
            : AppColors.card,
      ),
      checkColor: const WidgetStatePropertyAll(AppColors.foreground),
      side: const BorderSide(
        color: AppColors.foreground,
        width: AppBorder.thin,
      ),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.foreground,
      selectionColor: AppColors.accent,
    ),
    // Used by the toy-styled message at the bottom of the screen.
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
