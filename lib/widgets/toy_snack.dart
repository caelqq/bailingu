import 'package:flutter/material.dart';

import '../strings.dart';
import '../theme/app_theme.dart';
import 'layout.dart';
import 'toy_surface.dart';

/// A small message at the bottom of the screen in the toy style
/// (replaces the default dark Material snackbar).
void showToySnack(
  BuildContext context,
  String text, {
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 3),
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: duration,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        // lift the message above the floating menu on tab screens
        margin: EdgeInsets.fromLTRB(
          AppSpace.lg,
          0,
          AppSpace.lg,
          InShell.of(context) ? AppSize.navClearance - 20 : AppSpace.lg,
        ),
        behavior: SnackBarBehavior.floating,
        content: ToySurface(
          color: AppColors.yellow,
          radius: AppRadius.md,
          depth: AppShadow.small,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.sm,
          ),
          child: Row(
            children: [
              Expanded(child: Text(text, style: body(AppText.small))),
              if (actionLabel != null)
                TextButton(
                  onPressed: () {
                    messenger.hideCurrentSnackBar();
                    onAction?.call();
                  },
                  style: TextButton.styleFrom(
                    minimumSize: const Size(AppSize.minTap, AppSize.minTap),
                    foregroundColor: AppColors.foreground,
                  ),
                  child: Text(
                    actionLabel,
                    style: display(AppText.normal).copyWith(
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
}

/// Message for a stop that is not built yet.
void comingSoon(BuildContext context) => showToySnack(
  context,
  S.notReadyYet,
  duration: const Duration(seconds: 2),
);
