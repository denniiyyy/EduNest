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

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  final resetButton = find.descendant(
    of: find.byType(AppBar),
    matching: find.text('Reset'),
  );
  final dialogReset = find.widgetWithText(ElevatedButton, 'Reset');
  const emptyMessage = 'The form is already empty.';

  Future<void> openCalculator(WidgetTester tester) async {
    useTallScreen(tester);
    await startApp(tester);
    await tapAndSettle(tester, tab('Calculate'));
  }

  // Change a text field, a dropdown and the number of subjects
  Future<void> fillForm(WidgetTester tester) async {
    await tester.enterText(field('Full Name *'), 'Aina');
    await tester.enterText(field('Student ID *'), '52213124001');
    await tester.enterText(field('Subject 1 *'), 'Maths');
    await tapAndSettle(tester, find.text('Semester 1'));
    await tapAndSettle(tester, find.text('Semester 2').last);
    await tapAndSettle(tester, find.text('Add Another Subject'));
  }

  void expectFormKept() {
    expect(find.text('Reset Form?'), findsNothing);
    expect(find.text('Aina'), findsOneWidget);
    expect(find.text('52213124001'), findsOneWidget);
    expect(find.text('Maths'), findsOneWidget);
    expect(find.text('Semester 2'), findsOneWidget);
    expect(field('Subject 3 *'), findsOneWidget);
  }

  testWidgets('Cancel, tapping outside and Android back keep the form',
      (tester) async {
    await openCalculator(tester);
    await fillForm(tester);

    await tapAndSettle(tester, resetButton);
    expect(find.text('Reset Form?'), findsOneWidget);
    expect(
      find.text(
        'This will clear your details and all subjects. Saved semesters are not affected.',
      ),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.text('Cancel'));
    expectFormKept();

    await tapAndSettle(tester, resetButton);
    expect(find.text('Reset Form?'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expectFormKept();

    await tapAndSettle(tester, resetButton);
    expect(find.text('Reset Form?'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expectFormKept();
  });

  testWidgets('Reset clears the whole form', (tester) async {
    await openCalculator(tester);
    await fillForm(tester);

    await tapAndSettle(tester, resetButton);
    await tapAndSettle(tester, dialogReset);

    expect(find.text('Aina'), findsNothing);
    expect(find.text('52213124001'), findsNothing);
    expect(find.text('Maths'), findsNothing);
    expect(find.text('Semester 1'), findsOneWidget);
    expect(field('Subject 2 *'), findsOneWidget);
    expect(field('Subject 3 *'), findsNothing);
    expect(find.text('Form has been reset.'), findsOneWidget);

    // The form now counts as untouched again
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await tapAndSettle(tester, resetButton);
    expect(find.text('Reset Form?'), findsNothing);
    expect(find.text(emptyMessage), findsOneWidget);
  });

  testWidgets('An untouched form shows a message and no dialog',
      (tester) async {
    await openCalculator(tester);
    // Old error messages do not count as typing, and are cleared
    await tapAndSettle(tester, find.text('Calculate & Save Result'));
    expect(find.text('Full name is required.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);

    await tapAndSettle(tester, resetButton);
    expect(find.text('Reset Form?'), findsNothing);
    expect(find.text(emptyMessage), findsOneWidget);
    expect(find.text('Full name is required.'), findsNothing);
    expect(find.text('3'), findsNWidgets(2)); // Default credit hours stay
  });

  testWidgets('Deleted text does not come back after Reset', (tester) async {
    await openCalculator(tester);
    await tester.enterText(field('Full Name *'), 'Aina');
    await tester.enterText(field('Subject 1 *'), 'Maths');
    await tapAndSettle(tester, find.text('Add Another Subject'));
    await tapAndSettle(tester, find.byTooltip('Remove Subject').last);
    await tester.enterText(field('Full Name *'), '');
    await tester.enterText(field('Subject 1 *'), '');
    await tapAndSettle(tester, resetButton);
    expect(find.text(emptyMessage), findsOneWidget);
    expect(find.text('Aina'), findsNothing);
    expect(find.text('Maths'), findsNothing);
  });

  testWidgets('Changing only the credit hours counts as touched',
      (tester) async {
    await openCalculator(tester);
    await tester.enterText(find.text('3').first, '4');
    await tapAndSettle(tester, resetButton);
    expect(find.text('Reset Form?'), findsOneWidget);
  });
}
