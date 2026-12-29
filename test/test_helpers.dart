import 'dart:io';

import 'package:edureach_app/database/database_helper.dart';
import 'package:edureach_app/main.dart';
import 'package:edureach_app/models/academic_record_model.dart';
import 'package:edureach_app/models/app_settings.dart';
import 'package:edureach_app/models/student_model.dart';
import 'package:edureach_app/widgets/edunest_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

late Directory _tempFolder;

// Use a real SQLite database in a temporary folder
Future<void> setUpTestDatabase() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfiNoIsolate;
  _tempFolder = await Directory.systemTemp.createTemp('edunest_test');
  await databaseFactory.setDatabasesPath(_tempFolder.path);
}

Future<void> tearDownTestDatabase() async {
  final db = await DatabaseHelper.instance.database;
  await db.close();
  await _tempFolder.delete(recursive: true);
}

// Start with these saved settings, as if the app was just opened
Future<void> useSettings([Map<String, Object> saved = const {}]) async {
  SharedPreferences.setMockInitialValues(saved);
  PackageInfo.setMockInitialValues(
    appName: 'EduNest',
    packageName: 'com.unikl.sdg4.edureach_app',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  await AppSettings.instance.load();
}

Future<void> clearStudents() async {
  final db = await DatabaseHelper.instance.database;
  await db.delete('academic_records');
  await db.delete('students');
}

// Save one student record directly and return its record id
Future<int> addRecord({
  String name = 'Ali',
  String code = '52213124001',
  String semester = 'Semester 1',
  double gpa = 3.0,
  int credits = 3,
}) async {
  final studentId = await DatabaseHelper.instance.getOrInsertStudent(
    StudentModel(
      name: name,
      studentCode: code,
      educationLevel: 'Degree',
      createdAt: '2026-01-01 10:00',
    ),
  );
  return DatabaseHelper.instance.insertAcademicRecord(
    AcademicRecordModel(
      studentId: studentId,
      semester: semester,
      subjectsSummary: 'Mobile Computing | $credits Cr | B (3.00)',
      totalSubjects: 1,
      totalCredits: credits,
      calculatedGpa: gpa,
      recommendedHours: credits * 2,
      eligibilityStatus: 'Good Standing & Partial Aid Eligible',
      createdAt: '2026-01-01 10:00',
    ),
  );
}

// Give the database real time to answer, then finish the animations
Future<void> settle(WidgetTester tester) async {
  for (int i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await settle(tester);
}

Future<void> startApp(WidgetTester tester) async {
  await tester.pumpWidget(const EduNestApp());
  await settle(tester);
}

// Taller than the default test screen, so whole dialogs fit on it.
// It is wider than a phone because letters in the test font are very wide.
void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Finder tab(String label) => find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text(label),
    );

Future<void> openAdminLogin(WidgetTester tester) async {
  await tapAndSettle(tester, find.byType(EduNestLogo));
  await tapAndSettle(tester, find.text('Admin Login'));
}

Future<void> openSettings(WidgetTester tester) async {
  await tapAndSettle(tester, find.byType(EduNestLogo));
  await tapAndSettle(tester, find.text('Settings'));
}

Future<void> submitLogin(WidgetTester tester, String password) async {
  await tester.enterText(find.widgetWithText(TextField, 'Username'), 'admin');
  await tester.enterText(find.widgetWithText(TextField, 'Password'), password);
  await tapAndSettle(tester, find.widgetWithText(ElevatedButton, 'Login'));
}

// Open the dashboard and wait for the "Login successful" message to go away,
// because it covers the buttons at the bottom of the page
Future<void> openDashboard(WidgetTester tester) async {
  useTallScreen(tester);
  await startApp(tester);
  await openAdminLogin(tester);
  await submitLogin(tester, 'admin123');
  await tester.pump(const Duration(seconds: 5));
  await settle(tester);
}
