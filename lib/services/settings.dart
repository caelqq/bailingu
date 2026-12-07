import 'package:flutter/widgets.dart';

/// Simple app settings. (Stage B saves these on the device.)
class AppSettings {
  /// "Reduce motion": turns off decorative animation.
  static final reduceMotionPref = ValueNotifier<bool>(false);

  /// "Light effects": keeps the look but drops the decorative extras
  /// (fireflies, drifting clouds) so weak computers stay smooth.
  /// [lightPref] is the parent's choice; [lightAuto] is switched on by the
  /// frame-time monitor when the app is running slowly.
  static final lightPref = ValueNotifier<bool>(false);
  static final lightAuto = ValueNotifier<bool>(false);
}

/// True when the decorative extras should be skipped.
bool lightEffects() =>
    AppSettings.lightPref.value || AppSettings.lightAuto.value;

/// True if decorative animation should be skipped: either the phone/browser
/// asks for it, or the parent turned it on in settings.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations == true ||
    AppSettings.reduceMotionPref.value;
