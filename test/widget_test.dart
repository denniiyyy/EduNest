import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:edureach_app/screens/result_screen.dart';
import 'package:edureach_app/models/academic_record_model.dart';

void main() {
  testWidgets('ResultScreen renders GPA, CGPA, subjects, and Export PDF button',
      (WidgetTester tester) async {
    final sampleRecord = AcademicRecordModel(
      recordId: 1,
      studentId: 1,
      studentName: 'Ali Bin Ahmad',
      studentCode: '52213124001',
      educationLevel: 'Degree',
      semester: 'Semester 2',
      subjectsSummary: 'Mobile Computing | 3 Cr | A (4.00)',
      totalSubjects: 5,
      totalCredits: 15,
      calculatedGpa: 3.65,
      recommendedHours: 30,
      eligibilityStatus: "Dean's List & Full Scholarship Eligible",
      createdAt: '2026-12-19 21:00',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ResultScreen(
          studentName: 'Ali Bin Ahmad',
          educationLevel: 'Degree',
          record: sampleRecord,
          overallCgpa: 3.58,
          semesterCount: 2,
        ),
      ),
    );

    expect(find.text('3.65 / 4.00'), findsOneWidget);
    expect(find.text('Student ID: 52213124001'), findsOneWidget);
    expect(find.text('Overall CGPA: 3.58 (2 saved semester(s))'), findsOneWidget);
    expect(find.text('Mobile Computing | 3 Cr | A (4.00)'), findsOneWidget);
    expect(find.text('15 Credits'), findsOneWidget);
    expect(find.text('30 hrs / wk'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    expect(find.text('Export Report as PDF'), findsOneWidget);
  });
}
