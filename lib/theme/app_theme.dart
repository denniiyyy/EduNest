import 'package:flutter/material.dart';
import 'app_colors.dart';

// Default styles for widgets that do not set their own colours
ThemeData buildLightTheme() {
  const colors = AppColors.light;
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: colors.accent,
      secondary: colors.adminText,
    ),
    scaffoldBackgroundColor: colors.page,
    dialogTheme: DialogThemeData(backgroundColor: colors.card),
    useMaterial3: true,
  );
}

ThemeData buildDarkTheme() {
  const colors = AppColors.dark;
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: colors.primary,
      primary: colors.accent,
      secondary: colors.adminText,
      surface: colors.card,
      onSurface: colors.text,
      onSurfaceVariant: colors.secondaryText, // labels and hints
      outline: colors.border,
      error: colors.errorText,
      inverseSurface: colors.message, // plain snackbars
      onInverseSurface: colors.onFilled, // text on every snackbar
    ),
    scaffoldBackgroundColor: colors.page,
    canvasColor: colors.mutedFill, // dropdown menus
    dialogTheme: DialogThemeData(backgroundColor: colors.card),
    // The normal disabled style is too faint on a dark page
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        disabledBackgroundColor: colors.mutedFill,
        disabledForegroundColor: colors.secondaryText,
      ),
    ),
    useMaterial3: true,
  );
}
