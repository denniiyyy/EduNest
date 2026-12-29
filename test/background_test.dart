import 'package:edureach_app/models/app_settings.dart';
import 'package:edureach_app/screens/result_screen.dart';
import 'package:edureach_app/theme/app_colors.dart';
import 'package:edureach_app/widgets/edunest_logo.dart';
import 'package:edureach_app/widgets/pattern_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(setUpTestDatabase);
  setUp(() async {
    await clearStudents();
    await useSettings();
  });
  tearDownAll(tearDownTestDatabase);

  // The painter behind the page that is on screen now
  PatternPainter painterOnPage(WidgetTester tester) {
    final paint = find.descendant(
      of: find.byType(PatternBackground),
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is PatternPainter,
      ),
    );
    return tester.widget<CustomPaint>(paint.first).painter! as PatternPainter;
  }

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pump();
    await tapAndSettle(tester, find.text(label));
  }

  test('Geometry is the default, also for an unknown saved value', () async {
    expect(AppSettings.instance.background, BackgroundPattern.geometry);
    await useSettings({'background': 'circuit'});
    expect(AppSettings.instance.background, BackgroundPattern.circuit);
    await useSettings({'background': 'flowers'});
    expect(AppSettings.instance.background, BackgroundPattern.geometry);
  });

  testWidgets('Every choice shows at once and is saved', (tester) async {
    await startApp(tester);
    await openSettings(tester);
    for (final (label, pattern) in [
      ('None', BackgroundPattern.none),
      ('Geometry', BackgroundPattern.geometry),
      ('Circles and Stripes', BackgroundPattern.circlesAndStripes),
      ('Circuit', BackgroundPattern.circuit),
    ]) {
      await choose(tester, label);
      expect(painterOnPage(tester).pattern, pattern);

      // Forget it, then load what was written to the phone
      AppSettings.instance.background = BackgroundPattern.geometry;
      await AppSettings.instance.load();
      expect(AppSettings.instance.background, pattern);
    }
  });

  testWidgets('Changing it keeps the form, the tab and the admin login',
      (tester) async {
    await openDashboard(tester);
    await tapAndSettle(tester, find.text('Back to main page'));
    await tapAndSettle(tester, tab('Calculate'));
    final nameField = find.widgetWithText(TextFormField, 'Full Name *');
    await tester.enterText(nameField, 'Half done');
    await tapAndSettle(tester, tab('Info'));

    for (final label in ['None', 'Circuit', 'None']) {
      await openSettings(tester);
      await choose(tester, label);
      await tapAndSettle(tester, find.byType(BackButton));
      expect(
        tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar)).currentIndex,
        0,
      );
    }
    await tapAndSettle(tester, find.byType(EduNestLogo));
    expect(find.text('Admin Dashboard'), findsOneWidget); // Still logged in
    await tapAndSettle(tester, tab('Calculate'));
    expect(
      tester.widget<TextFormField>(nameField).controller!.text,
      'Half done',
    );
  });

  for (final (mode, colors) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    testWidgets('It is on the student pages but not on admin pages ($mode)',
        (tester) async {
      await useSettings({'themeMode': mode});
      await tester.runAsync(addRecord);
      useTallScreen(tester);
      await startApp(tester);

      // The pattern fills the body: from under the AppBar to the bottom bar,
      // or to the end of the screen on the full-screen pages
      void expectPattern() {
        final area = tester.getRect(find.byType(PatternBackground));
        final nav = find.byType(BottomNavigationBar);
        expect(area.top, tester.getRect(find.byType(AppBar)).bottom);
        expect(area.width, 800);
        expect(
          area.bottom,
          nav.evaluate().isEmpty ? 1200 : lessThanOrEqualTo(tester.getRect(nav).top),
        );
        final painter = painterOnPage(tester);
        expect(painter.pageColor, colors.page);
        expect(painter.lineColor, colors.accent.withValues(alpha: 0.14));
      }

      expectPattern(); // Info
      await tapAndSettle(tester, tab('Books'));
      expectPattern();
      await tapAndSettle(tester, tab('Calculate'));
      expectPattern();
      await tapAndSettle(tester, find.text('View My Saved Semesters & CGPA'));
      await tester.enterText(find.byType(TextField).last, '52213124001');
      await tapAndSettle(tester, find.text('Check'));
      await tapAndSettle(tester, find.textContaining('Semester 1 — GPA'));
      expect(find.byType(ResultScreen), findsOneWidget);
      expectPattern();
      await tapAndSettle(tester, find.byType(BackButton));
      await tapAndSettle(tester, tab('Info'));
      await openSettings(tester);
      expectPattern();
      await tapAndSettle(tester, find.byType(BackButton));

      await openAdminLogin(tester);
      expect(find.text('Administrator Login'), findsOneWidget);
      expect(find.byType(PatternBackground), findsNothing);
      await submitLogin(tester, 'admin123');
      expect(find.text('Admin Dashboard'), findsOneWidget);
      expect(find.byType(PatternBackground), findsNothing);
    });
  }

  testWidgets('Settings fits a small phone with large text', (tester) async {
    await useSettings({'largeText': true});
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester);
    await openSettings(tester); // An overflow would fail the test
    await tester.ensureVisible(find.text('Circles and Stripes'));
    await settle(tester);
    expect(find.text('Circles and Stripes'), findsOneWidget);
  });

  test('It is drawn again only when the pattern or a colour changes', () {
    PatternPainter painter({
      BackgroundPattern pattern = BackgroundPattern.circuit,
      Color line = Colors.green,
    }) =>
        PatternPainter(pattern: pattern, pageColor: Colors.white, lineColor: line);

    expect(painter().shouldRepaint(painter()), isFalse);
    expect(
      painter().shouldRepaint(painter(pattern: BackgroundPattern.none)),
      isTrue,
    );
    expect(painter().shouldRepaint(painter(line: Colors.red)), isTrue);
  });
}
