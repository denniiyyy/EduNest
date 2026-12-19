import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:edureach_app/screens/result_screen.dart';
import 'package:edureach_app/models/academic_record_model.dart';

void main() {
  testWidgets('ResultScreen renders GPA, credits, and Export PDF button',
      (WidgetTester tester) async {
    final sampleRecord = AcademicRecordModel(
      recordId: 1,
      studentId: 1,
      studentName: 'Ali Bin Ahmad',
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
        ),
      ),
    );

    expect(find.text('3.65 / 4.00'), findsOneWidget);
    expect(find.text('15 Credits'), findsOneWidget);
    expect(find.text('30 hrs / wk'), findsOneWidget);
    expect(find.text('Export Report as PDF'), findsOneWidget);
  });
}
