import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'toy_surface.dart';

/// The big rounded text box.
class ToyInput extends StatelessWidget {
  const ToyInput({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.formatters,
    this.fontSize = 28,
    this.semanticLabel,
  });
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? formatters;
  final double fontSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return ToySurface(
      radius: AppRadius.lg - 2,
      depth: AppShadow.medium,
      child: Semantics(
        label: semanticLabel ?? hint,
        textField: true,
        child: TextField(
        controller: controller,
        onChanged: onChanged,
        inputFormatters: formatters,
        cursorColor: AppColors.foreground,
        style: display(fontSize),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: display(fontSize, color: AppColors.hint),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 17,
            vertical: 14,
          ),
        ),
        ),
      ),
    );
  }
}
