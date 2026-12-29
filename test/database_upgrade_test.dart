import 'package:edureach_app/database/database_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_helpers.dart';

// Builds the tables exactly as version 3 of the app had them
Future<void> _createVersion3(Database db, int version) async {
  await db.execute('''
    CREATE TABLE admins (
      admin_id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      full_name TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE students (
      student_id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT NOT NULL,
      education_level TEXT NOT NULL,
      created_at TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE academic_records (
      record_id INTEGER PRIMARY KEY AUTOINCREMENT,
      student_id INTEGER NOT NULL,
      semester TEXT NOT NULL DEFAULT 'Semester 1',
      subjects_summary TEXT NOT NULL DEFAULT '',
      total_subjects INTEGER NOT NULL,
      total_credits INTEGER NOT NULL,
      calculated_gpa REAL NOT NULL,
      recommended_hours INTEGER NOT NULL,
      eligibility_status TEXT NOT NULL,
      created_at TEXT NOT NULL,
      FOREIGN KEY (student_id) REFERENCES students (student_id) ON DELETE CASCADE
    )
  ''');
  await db.insert('students', {
    'student_id': 7,
    'name': 'Ali',
    'email': '52213124001',
    'education_level': 'Degree',
    'created_at': '2026-01-01 10:00',
  });
  await db.insert('academic_records', {
    'record_id': 9,
    'student_id': 7,
    'semester': 'Semester 2',
    'subjects_summary': 'Maths | 3 Cr | A (4.00)',
    'total_subjects': 1,
    'total_credits': 3,
    'calculated_gpa': 4.0,
    'recommended_hours': 6,
    'eligibility_status': 'Test status',
    'created_at': '2026-01-01 10:00',
  });
}

void main() {
  setUpAll(setUpTestDatabase);
  tearDownAll(tearDownTestDatabase);

  test('Upgrading from version 3 keeps the student and the record', () async {
    final path = join(await getDatabasesPath(), 'edunest.db');
    final oldDb = await openDatabase(
      path,
      version: 3,
      onCreate: _createVersion3,
    );
    await oldDb.close();

    // Opening through the app runs the upgrade
    final db = await DatabaseHelper.instance.database;
    expect(await db.getVersion(), 4);

    final students = await DatabaseHelper.instance.getAllStudents();
    expect(students.single.studentCode, '52213124001');

    final records = await DatabaseHelper.instance.getAllAcademicRecords();
    expect(records.single.recordId, 9);
    expect(records.single.studentName, 'Ali');
    expect(records.single.semester, 'Semester 2');
    expect(records.single.subjectsSummary, 'Maths | 3 Cr | A (4.00)');
    expect(records.single.calculatedGpa, 4.0);

    // The link between the tables still works after the upgrade
    expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    await db.delete('students');
    expect(await db.query('academic_records'), isEmpty);
  });
}
