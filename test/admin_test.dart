import 'package:edureach_app/database/database_helper.dart';
import 'package:edureach_app/models/academic_record_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(setUpTestDatabase);
  setUp(clearStudents);
  tearDownAll(tearDownTestDatabase);

  Finder field(String label) => find.widgetWithText(TextField, label);

  Future<List<AcademicRecordModel>> records(WidgetTester tester) async =>
      (await tester.runAsync(DatabaseHelper.instance.getAllAcademicRecords))!;

  testWidgets('Admin can see the subjects of a record', (tester) async {
    await tester.runAsync(addRecord);
    await openDashboard(tester);
    const subject = 'Mobile Computing | 3 Cr | B (3.00)';
    expect(find.text(subject), findsNothing);
    await tapAndSettle(tester, find.text('View subjects'));
    expect(find.text(subject), findsOneWidget);
  });

  testWidgets('Editing sets the status from the GPA and updates the student',
      (tester) async {
    await tester.runAsync(() async {
      await addRecord(semester: 'Semester 1');
      await addRecord(semester: 'Semester 2');
    });
    await openDashboard(tester);
    await tapAndSettle(tester, find.text('Edit').first);
    await tester.enterText(field('Full Name'), 'Ali Corrected');
    await tester.enterText(field('Student ID'), '99887766');
    await tester.enterText(field('GPA (0.00 - 4.00)'), '2.00');
    await tester.pump();
    expect(find.text('Academic Support Needed'), findsOneWidget);
    await tapAndSettle(tester, find.text('Save Changes'));

    final saved = await records(tester);
    expect(saved.first.calculatedGpa, 2.0);
    expect(saved.first.eligibilityStatus, 'Academic Support Needed');
    // Name and ID change on both semesters
    expect(saved.map((r) => r.studentName).toSet(), {'Ali Corrected'});
    expect(saved.map((r) => r.studentCode).toSet(), {'99887766'});
  });

  testWidgets('Editing refuses a bad ID, a used ID and a duplicate semester',
      (tester) async {
    await tester.runAsync(() async {
      await addRecord(name: 'Siti', code: '11112222');
      await addRecord(semester: 'Semester 1');
      await addRecord(semester: 'Semester 2');
    });
    await openDashboard(tester);
    await tapAndSettle(tester, find.text('Edit').first); // Ali, Semester 2

    await tester.enterText(field('Student ID'), '123');
    await tapAndSettle(tester, find.text('Save Changes'));
    expect(find.textContaining('6-12 digits'), findsOneWidget);

    await tester.enterText(field('Student ID'), '11112222');
    await tapAndSettle(tester, find.text('Save Changes'));
    expect(find.textContaining('belongs to another student'), findsOneWidget);

    await tester.enterText(field('Student ID'), '52213124001');
    await tapAndSettle(tester, find.text('Semester 2').last);
    await tapAndSettle(tester, find.text('Semester 1').last);
    await tapAndSettle(tester, find.text('Save Changes'));
    expect(find.textContaining('already saved for this student'), findsOneWidget);

    final saved = await records(tester);
    expect(saved.first.semester, 'Semester 2');
    expect(saved.first.studentCode, '52213124001');
  });

  test('Deleting the last record also deletes the student', () async {
    await addRecord(semester: 'Semester 1');
    await addRecord(semester: 'Semester 2');
    final db = DatabaseHelper.instance;
    var saved = await db.getAllAcademicRecords();

    await db.deleteAcademicRecord(saved[0]);
    expect(await db.getAllStudents(), hasLength(1));
    await db.deleteAcademicRecord(saved[1]);
    expect(await db.getAllStudents(), isEmpty);
  });

  testWidgets('Resource link is checked, saved and shown on Info',
      (tester) async {
    await openDashboard(tester);
    await tapAndSettle(tester, find.text('Resources'));
    await tapAndSettle(tester, find.text('Add Manual'));
    await tester.enterText(field('Title *'), 'Linked resource');
    await tester.enterText(field('Author *'), 'Tester');
    await tester.enterText(field('Description *'), 'Test');
    await tester.enterText(field('Link (optional)'), 'not a link');
    await tapAndSettle(tester, find.text('Add Resource'));
    expect(find.textContaining('Enter a full link'), findsOneWidget);

    await tester.enterText(field('Link (optional)'), 'https://openlibrary.org');
    await tapAndSettle(tester, find.text('Add Resource'));
    expect(find.text('New resource added to database!'), findsOneWidget);

    // The category is "Study Tips", so the button comes from the link alone
    await tapAndSettle(tester, find.text('Back to main page'));
    expect(find.text('Linked resource'), findsOneWidget);
    expect(find.text('Read / Open Link'), findsOneWidget);
  });

  testWidgets('PDF export with no matching records shows a message',
      (tester) async {
    await tester.runAsync(addRecord);
    await openDashboard(tester);
    await tester.enterText(find.byType(TextField), 'nobody');
    await tapAndSettle(tester, find.byTooltip('Export Summary PDF'));
    expect(find.textContaining('nothing to export'), findsOneWidget);
  });
}
