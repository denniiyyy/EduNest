import 'package:flutter/material.dart';

// Every colour in the app, named by purpose, in a light set and a dark set.
// Use it in a widget like this: AppColors.of(context).primary
class AppColors {
  // Student screens
  final Color gradientCentre; // bars and SDG 4 card, see GradientBar
  final Color gradientEdge;
  final Color primary; // filled buttons
  final Color accent; // icons, links, selected tab, focused border
  final Color primaryDarkText; // heading on primaryTint
  final Color primaryTint; // resources counter

  // Admin screens and secondary buttons
  final Color admin; // bars and filled buttons
  final Color adminText; // text, icons and thin borders
  final Color adminTint; // chips and information boxes

  // Backgrounds, text and borders
  final Color onFilled; // text and icons on a filled bar or button
  final Color page;
  final Color card; // cards, dialogs and input fields
  final Color innerCard; // subject rows inside a card
  final Color mutedFill; // read-only field and plain badge
  final Color disabledButton; // solid, so the pattern does not show through
  final Color text;
  final Color secondaryText;
  final Color border;
  final Color borderLight;

  // Messages. Red always means a problem or a delete.
  final Color error; // snackbars and delete buttons
  final Color errorText;
  final Color errorTint;
  final Color success; // snackbars
  final Color successText;
  final Color successTint;
  final Color warningText;
  final Color warningTint;
  final Color message; // plain snackbars

  const AppColors({
    required this.gradientCentre,
    required this.gradientEdge,
    required this.primary,
    required this.accent,
    required this.primaryDarkText,
    required this.primaryTint,
    required this.admin,
    required this.adminText,
    required this.adminTint,
    required this.onFilled,
    required this.page,
    required this.card,
    required this.innerCard,
    required this.mutedFill,
    required this.disabledButton,
    required this.text,
    required this.secondaryText,
    required this.border,
    required this.borderLight,
    required this.error,
    required this.errorText,
    required this.errorTint,
    required this.success,
    required this.successText,
    required this.successTint,
    required this.warningText,
    required this.warningTint,
    required this.message,
  });

  static const light = AppColors(
    gradientCentre: Color(0xFF007B64),
    gradientEdge: Color(0xFF00624E),
    primary: Color(0xFF18725F),
    accent: Color(0xFF18725F),
    primaryDarkText: Color(0xFF0B5D47),
    primaryTint: Color(0xFFE3F2ED),
    admin: Color(0xFF2C4A6E),
    adminText: Color(0xFF2C4A6E),
    adminTint: Color(0xFFEEF4FA),
    onFilled: Color(0xFFFFFFFF),
    page: Color(0xFFF5F5F5),
    card: Color(0xFFFFFFFF),
    innerCard: Color(0xFFFAFAFA),
    mutedFill: Color(0xFFF4F4F4),
    disabledButton: Color(0xFFDADBDB),
    text: Color(0xFF222222),
    secondaryText: Color(0xFF616161),
    border: Color(0xFF333333),
    borderLight: Color(0xFF9E9E9E),
    error: Color(0xFFA61C1C),
    errorText: Color(0xFF9B1C1C),
    errorTint: Color(0xFFFDECEC),
    success: Color(0xFF1E5631),
    successText: Color(0xFF1E5631),
    successTint: Color(0xFFEDF7F0),
    warningText: Color(0xFF7A5200),
    warningTint: Color(0xFFFFF8E6),
    message: Color(0xFF2D322C),
  );

  static const dark = AppColors(
    gradientCentre: Color(0xFF005241),
    gradientEdge: Color(0xFF003B2F),
    primary: Color(0xFF18725F),
    accent: Color(0xFF5FCBA6),
    primaryDarkText: Color(0xFFA8E0CC),
    primaryTint: Color(0xFF16302A),
    admin: Color(0xFF2C4A6E),
    adminText: Color(0xFF9CC2EA),
    adminTint: Color(0xFF1C2A3A),
    onFilled: Color(0xFFFFFFFF),
    page: Color(0xFF121212),
    card: Color(0xFF1E1E1E),
    innerCard: Color(0xFF1E1E1E),
    mutedFill: Color(0xFF2A2A2A),
    disabledButton: Color(0xFF2A2A2A),
    text: Color(0xFFE6E6E6),
    secondaryText: Color(0xFFB0B0B0),
    border: Color(0xFF5A5A5A),
    borderLight: Color(0xFF5A5A5A),
    error: Color(0xFFA61C1C),
    errorText: Color(0xFFF2A3A3),
    errorTint: Color(0xFF3A1D1D),
    success: Color(0xFF1E5631),
    successText: Color(0xFF9FD8AE),
    successTint: Color(0xFF1A2E20),
    warningText: Color(0xFFF0C674),
    warningTint: Color(0xFF332A14),
    message: Color(0xFF424242),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
