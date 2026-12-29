import 'package:edureach_app/models/app_settings.dart';
import 'package:edureach_app/screens/settings_screen.dart';
import 'package:edureach_app/theme/app_colors.dart';
import 'package:edureach_app/widgets/edunest_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(setUpTestDatabase);
  setUp(() async {
    await clearStudents();
    await useSettings();
  });
  tearDownAll(tearDownTestDatabase);

  const aliDetails = {
    'name': 'Ali',
    'studentId': '52213124001',
    'educationLevel': 'Diploma',
  };
  Finder field(String label) => find.widgetWithText(TextFormField, label);
  final resetButton = find.descendant(
    of: find.byType(AppBar),
    matching: find.text('Reset'),
  );

  bool isDark(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).last)).brightness ==
      Brightness.dark;

  String textIn(WidgetTester tester, String label) =>
      tester.widget<TextFormField>(field(label)).controller!.text;

  testWidgets('Settings is last in the top bar and opens full screen',
      (tester) async {
    useTallScreen(tester);
    await startApp(tester);
    await tapAndSettle(tester, find.byType(EduNestLogo));
    expect(
      tester.getTopLeft(find.text('Settings')).dy,
      greaterThan(tester.getTopLeft(find.text('Admin Login')).dy),
    );

    await tapAndSettle(tester, find.text('Settings'));
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.textContaining('Version 1.0.0'), findsOneWidget);

    // Back on Info, the top bar is closed
    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.byType(SettingsScreen), findsNothing);
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('Dark mode keeps the form, the tab and the admin login',
      (tester) async {
    await openDashboard(tester);
    await tapAndSettle(tester, find.text('Back to main page'));
    await tapAndSettle(tester, tab('Calculate'));
    await tester.enterText(field('Full Name *'), 'Half done');
    await tapAndSettle(tester, tab('Info'));

    await tapAndSettle(tester, find.byType(EduNestLogo));
    expect(
      tester.getTopLeft(find.text('Settings')).dy,
      greaterThan(tester.getTopLeft(find.text('Logout')).dy),
    );
    await tapAndSettle(tester, find.text('Settings'));
    expect(isDark(tester), isFalse);
    await tapAndSettle(tester, find.text('Dark'));
    expect(isDark(tester), isTrue);
    await tapAndSettle(tester, find.byType(BackButton));

    expect(
      tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar)).currentIndex,
      0,
    );
    await tapAndSettle(tester, find.byType(EduNestLogo));
    expect(find.text('Admin Dashboard'), findsOneWidget); // Still logged in
    await tapAndSettle(tester, tab('Calculate'));
    expect(textIn(tester, 'Full Name *'), 'Half done');
  });

  testWidgets('Use phone setting follows the phone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await startApp(tester);
    expect(isDark(tester), isFalse); // Light is the default
    await openSettings(tester);
    await tapAndSettle(tester, find.text('Use phone setting'));
    expect(isDark(tester), isTrue);
  });

  testWidgets('Large text is 15% bigger than the phone text size',
      (tester) async {
    useTallScreen(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 1.2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await startApp(tester);
    await openSettings(tester);
    double scaled() =>
        MediaQuery.textScalerOf(tester.element(find.text('Large'))).scale(10);
    expect(scaled(), closeTo(12, 0.01));
    await tapAndSettle(tester, find.text('Large'));
    expect(scaled(), closeTo(13.8, 0.01));
  });

  testWidgets('Choices are saved and loaded again', (tester) async {
    useTallScreen(tester);
    await startApp(tester);
    await openSettings(tester);
    await tapAndSettle(tester, find.text('Dark'));
    await tapAndSettle(tester, find.text('Large'));
    await tester.enterText(field('Full Name'), 'Ali');
    await tester.enterText(field('Student ID'), '12');
    await tapAndSettle(tester, find.text('Save'));
    expect(
      find.text('Enter a valid numeric Student ID (6-12 digits).'),
      findsOneWidget,
    );
    expect(AppSettings.instance.name, isEmpty); // Nothing saved yet
    await tester.enterText(field('Student ID'), '52213124001');
    await tapAndSettle(tester, find.text('Save'));
    expect(find.text('My details saved.'), findsOneWidget);

    // Forget everything in memory, then load what was written to the phone
    final settings = AppSettings.instance;
    settings
      ..themeMode = ThemeMode.light
      ..largeText = false
      ..name = ''
      ..studentId = '';
    await settings.load();
    expect(settings.themeMode, ThemeMode.dark);
    expect(settings.largeText, isTrue);
    expect(settings.name, 'Ali');
    expect(settings.studentId, '52213124001');

    // Only settings are stored, never the admin password or login
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getKeys(),
      {'themeMode', 'largeText', 'name', 'studentId', 'educationLevel'},
    );
  });

  testWidgets('My details fill the form at start and after a reset',
      (tester) async {
    useTallScreen(tester);
    await useSettings(aliDetails);
    await startApp(tester);
    await tapAndSettle(tester, tab('Calculate'));
    expect(textIn(tester, 'Full Name *'), 'Ali');
    expect(textIn(tester, 'Student ID *'), '52213124001');
    expect(find.text('Diploma'), findsOneWidget);

    // Only the saved details are filled in, so the form is untouched
    await tapAndSettle(tester, resetButton);
    expect(find.text('Reset Form?'), findsNothing);
    expect(find.text('The form is already empty.'), findsOneWidget);
    expect(textIn(tester, 'Full Name *'), 'Ali');

    await tester.enterText(field('Full Name *'), 'Siti');
    await tapAndSettle(tester, resetButton);
    await tapAndSettle(tester, find.widgetWithText(ElevatedButton, 'Reset'));
    expect(textIn(tester, 'Full Name *'), 'Ali');
  });

  testWidgets('Saving my details never overwrites typed text', (tester) async {
    useTallScreen(tester);
    await startApp(tester);
    await tapAndSettle(tester, tab('Calculate'));
    await tester.enterText(field('Subject 1 *'), 'Maths');
    await tapAndSettle(tester, tab('Info'));
    await openSettings(tester);
    await tester.enterText(field('Full Name'), 'Ali');
    await tapAndSettle(tester, find.text('Save'));
    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, tab('Calculate'));
    expect(textIn(tester, 'Full Name *'), isEmpty);
    expect(textIn(tester, 'Subject 1 *'), 'Maths');
  });

  testWidgets('Saving and clearing my details updates an untouched form',
      (tester) async {
    useTallScreen(tester);
    await startApp(tester);
    await openSettings(tester);
    await tester.enterText(field('Full Name'), 'Ali');
    await tapAndSettle(tester, find.text('Save'));
    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, tab('Calculate'));
    expect(textIn(tester, 'Full Name *'), 'Ali');

    await tapAndSettle(tester, tab('Info'));
    await openSettings(tester);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await tapAndSettle(tester, find.text('Clear'));
    expect(textIn(tester, 'Full Name'), isEmpty);
    expect(AppSettings.instance.name, isEmpty);
    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, tab('Calculate'));
    expect(textIn(tester, 'Full Name *'), isEmpty);
  });

  // The PDF asks for a contrast of at least 4.5 to 1 for normal text
  test('Text is readable on its background in both themes', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + 0.05;
      final y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    for (final c in [AppColors.light, AppColors.dark]) {
      final pairs = [
        for (final fill in [
          c.gradientCentre,
          c.gradientEdge,
          c.primary,
          c.admin,
          c.error,
          c.success,
          c.message,
        ])
          (c.onFilled, fill),
        for (final back in [c.page, c.card, c.innerCard, c.mutedFill]) ...[
          (c.text, back),
          (c.secondaryText, back),
        ],
        (c.accent, c.card),
        (c.accent, c.primaryTint),
        (c.primaryDarkText, c.primaryTint),
        (c.adminText, c.card),
        (c.adminText, c.adminTint),
        (c.errorText, c.card),
        (c.errorText, c.errorTint),
        (c.successText, c.card),
        (c.successText, c.successTint),
        (c.warningText, c.card),
        (c.warningText, c.warningTint),
      ];
      for (final (text, back) in pairs) {
        expect(contrast(text, back), greaterThanOrEqualTo(4.5));
      }
    }
  });
}
