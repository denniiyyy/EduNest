import 'package:edureach_app/database/database_helper.dart';
import 'package:edureach_app/screens/result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(setUpTestDatabase);
  setUp(clearStudents);
  tearDownAll(tearDownTestDatabase);

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tapVisible(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pump();
    await tapAndSettle(tester, find.text(text));
  }

  Future<List> records(WidgetTester tester) async =>
      (await tester.runAsync(DatabaseHelper.instance.getAllAcademicRecords))!;

  testWidgets('Blank name and ID are refused even when scrolled far away',
      (tester) async {
    await startApp(tester);
    await tapAndSettle(tester, tab('Calculate'));
    for (int i = 0; i < 4; i++) {
      await tapVisible(tester, 'Add Another Subject');
    }
    for (int i = 1; i <= 6; i++) {
      await tester.enterText(field('Subject $i *'), 'Subject $i');
    }
    await tapVisible(tester, 'Calculate & Save Result');

    expect(find.byType(ResultScreen), findsNothing);
    expect(find.text('Full name is required.'), findsOneWidget);
    expect(find.text('Student ID is required.'), findsOneWidget);
    expect(await records(tester), isEmpty);
  });

  testWidgets('Saving the same semester again asks before replacing',
      (tester) async {
    await tester.runAsync(() => addRecord(name: 'Old Name', gpa: 2.0));
    await startApp(tester);
    await tapAndSettle(tester, tab('Calculate'));
    await tester.enterText(field('Full Name *'), 'New Name');
    await tester.enterText(field('Student ID *'), '52213124001');
    await tester.enterText(field('Subject 1 *'), 'Maths');
    await tester.enterText(field('Subject 2 *'), 'Physics');

    // Cancel changes nothing
    await tapVisible(tester, 'Calculate & Save Result');
    expect(
      find.text('Semester 1 is already saved. Replace it?'),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.text('Cancel'));
    expect(find.byType(ResultScreen), findsNothing);
    var saved = await records(tester);
    expect(saved.single.calculatedGpa, 2.0);
    expect(saved.single.studentName, 'Old Name');
    final oldId = saved.single.recordId;

    // Replace updates the same row
    await tapVisible(tester, 'Calculate & Save Result');
    await tapAndSettle(tester, find.text('Replace'));
    expect(find.byType(ResultScreen), findsOneWidget);
    expect(find.text('Overall CGPA: 4.00 (1 saved semester(s))'), findsOneWidget);
    saved = await records(tester);
    expect(saved.single.recordId, oldId);
    expect(saved.single.calculatedGpa, 4.0);
    expect(saved.single.studentName, 'New Name');
  });
}
