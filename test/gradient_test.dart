import 'package:edureach_app/screens/result_screen.dart';
import 'package:edureach_app/theme/app_colors.dart';
import 'package:edureach_app/widgets/edunest_logo.dart';
import 'package:edureach_app/widgets/gradient_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(setUpTestDatabase);
  setUp(clearStudents);
  tearDownAll(tearDownTestDatabase);

  // The gradient colours used inside the given bar or card
  List<Color> gradientBehind(WidgetTester tester, Finder bar) {
    final gradientBar = find.descendant(
      of: bar,
      matching: find.byType(GradientBar),
      matchRoot: true,
    );
    // It must really cover the bar, not just be there with no size
    expect(tester.getSize(gradientBar), tester.getSize(bar));
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: gradientBar,
        matching: find.byType(DecoratedBox),
      ).first,
    );
    return (box.decoration as BoxDecoration).gradient!.colors;
  }

  for (final (mode, colors) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    testWidgets('Every student bar shows the gradient in $mode mode',
        (tester) async {
      await useSettings({'themeMode': mode});
      await tester.runAsync(addRecord);
      final gradient = [colors.gradientCentre, colors.gradientEdge];
      Finder appBar(String title) => find.widgetWithText(AppBar, title);

      useTallScreen(tester);
      await startApp(tester);
      expect(gradientBehind(tester, appBar('EduNest')), gradient);
      expect(
        gradientBehind(
          tester,
          find.widgetWithText(GradientBar, 'SDG 4: Quality Education'),
        ),
        gradient,
      );
      await tapAndSettle(tester, tab('Books'));
      expect(
        gradientBehind(tester, appBar('Free Books (Open Library API)')),
        gradient,
      );

      await tapAndSettle(tester, tab('Calculate'));
      expect(
        gradientBehind(tester, appBar('GPA & Study Calculator')),
        gradient,
      );
      await tapAndSettle(tester, find.text('View My Saved Semesters & CGPA'));
      await tester.enterText(find.byType(TextField).last, '52213124001');
      await tapAndSettle(tester, find.text('Check'));
      await tapAndSettle(tester, find.textContaining('Semester 1 — GPA'));
      expect(find.byType(ResultScreen), findsOneWidget);
      expect(gradientBehind(tester, appBar('Academic Result')), gradient);
      await tapAndSettle(tester, find.byType(BackButton));

      await tapAndSettle(tester, tab('Info'));
      await openSettings(tester);
      expect(gradientBehind(tester, appBar('Settings')), gradient);
      await tapAndSettle(tester, find.byType(BackButton));

      // Admin: gradient on the way back, navy on the admin AppBar itself
      await tapAndSettle(tester, find.byType(EduNestLogo));
      await tapAndSettle(tester, find.text('Admin Login'));
      expect(
        gradientBehind(
          tester,
          find.widgetWithText(GradientBar, 'Back to main page'),
        ),
        gradient,
      );
      final adminBar = tester.widget<AppBar>(appBar('Admin Portal'));
      expect(adminBar.backgroundColor, colors.admin);
      expect(adminBar.flexibleSpace, isNull);
    });
  }
}
