import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

// The text field and dropdown style used by the calculator and Settings
InputDecoration outlinedInput(BuildContext context, String label, {String? hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    isDense: true,
    filled: true,
    fillColor: AppColors.of(context).card,
    border: const OutlineInputBorder(),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: AppColors.of(context).border),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: AppColors.of(context).accent, width: 1.8),
    ),
  );
}
