import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

// Closes a dialog the way a phone does: the keyboard slides away while the
// dialog is still fading out. Any "used after being disposed" fails the test.
Future<void> _closeWithKeyboard(WidgetTester tester, String button) async {
  await tester.showKeyboard(find.byType(TextField).last);
  tester.view.viewInsets = const FakeViewPadding(bottom: 400);
  await tester.pump(const Duration(milliseconds: 300));

  await tester.tap(find.widgetWithText(TextButton, button));
  for (int height = 350; height >= 0; height -= 50) {
    tester.view.viewInsets = FakeViewPadding(bottom: height.toDouble());
    await tester.pump(const Duration(milliseconds: 15));
  }
  await settle(tester);
  expect(tester.takeException(), isNull);
  expect(find.byType(AlertDialog), findsNothing);
}

void main() {
  setUpAll(() async {
    await setUpTestDatabase();
    await clearStudents();
    await addRecord();
  });
  tearDownAll(tearDownTestDatabase);

  testWidgets('Saved semesters dialog closes cleanly', (tester) async {
    useTallScreen(tester);
    await startApp(tester);
    await tapAndSettle(tester, tab('Calculate'));
    await tapAndSettle(tester, find.text('View My Saved Semesters & CGPA'));
    await _closeWithKeyboard(tester, 'Close');
  });

  testWidgets('Edit record dialog closes cleanly', (tester) async {
    await openDashboard(tester);
    await tapAndSettle(tester, find.text('Edit'));
    await _closeWithKeyboard(tester, 'Cancel');
  });

  testWidgets('Add resource dialog closes cleanly', (tester) async {
    await openDashboard(tester);
    await tapAndSettle(tester, find.text('Resources'));
    await tapAndSettle(tester, find.text('Add Manual'));
    await _closeWithKeyboard(tester, 'Cancel');
  });

  testWidgets('Import book dialog closes cleanly', (tester) async {
    await openDashboard(tester);
    await tapAndSettle(tester, find.text('Resources'));
    await tapAndSettle(tester, find.text('Import API Book'));
    await _closeWithKeyboard(tester, 'Close');
  });
}
