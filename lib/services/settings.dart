import 'package:flutter/widgets.dart';

/// Simple app settings. (Stage B saves these on the device.)
class AppSettings {
  /// "Reduce motion": turns off decorative animation.
  static final reduceMotionPref = ValueNotifier<bool>(false);
}

/// True if decorative animation should be skipped: either the phone/browser
/// asks for it, or the parent turned it on in settings.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations == true ||
    AppSettings.reduceMotionPref.value;
