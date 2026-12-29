import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/academic_record_model.dart';
import '../models/admin_model.dart';
import '../models/learning_resource_model.dart';
import '../models/student_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('edunest.db');
    return _database!;
  }

  // Hash password with SHA-256 before storing or checking admin login
  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 4,
      onConfigure: (db) async {
        // Enable SQLite foreign key constraints
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE academic_records ADD COLUMN semester TEXT NOT NULL DEFAULT 'Semester 1'",
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE academic_records ADD COLUMN subjects_summary TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        "ALTER TABLE learning_resources ADD COLUMN resource_url TEXT NOT NULL DEFAULT ''",
      );
    }
    if (oldVersion < 4) {
      // Dropping `students` also deletes its academic_records (ON DELETE CASCADE),
      // and foreign keys cannot be turned off here because onUpgrade runs inside
      // a transaction. So copy the records first and put them back afterwards.
      await db.execute(
        'CREATE TEMP TABLE records_backup AS SELECT * FROM academic_records',
      );
      await db.execute('''
        CREATE TABLE students_new (
          student_id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          student_code TEXT NOT NULL,
          education_level TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
      await db.execute('''
        INSERT INTO students_new (student_id, name, student_code, education_level, created_at)
        SELECT student_id, name, email, education_level, created_at FROM students
      ''');
      await db.execute('DROP TABLE students');
      await db.execute('ALTER TABLE students_new RENAME TO students');
      await db.execute('DELETE FROM academic_records');
      await db.execute(
        'INSERT INTO academic_records SELECT * FROM records_backup',
      );
      await db.execute('DROP TABLE records_backup');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    // Table 1: admins
    await db.execute('''
      CREATE TABLE admins (
        admin_id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        full_name TEXT NOT NULL
      )
    ''');

    // Table 2: students
    await db.execute('''
      CREATE TABLE students (
        student_id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        student_code TEXT NOT NULL,
        education_level TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Table 3: academic_records (FK -> students)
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

    // Table 4: learning_resources (FK -> admins)
    await db.execute('''
      CREATE TABLE learning_resources (
        resource_id INTEGER PRIMARY KEY AUTOINCREMENT,
        admin_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        resource_url TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        FOREIGN KEY (admin_id) REFERENCES admins (admin_id) ON DELETE CASCADE
      )
    ''');

    // Seed default admin account (username: admin, password: admin123)
    final adminId = await db.insert('admins', {
      'username': 'admin',
      'password_hash': hashPassword('admin123'),
      'full_name': 'SDG 4 System Admin',
    });

    // Seed initial SDG 4 learning resources
    final now = DateTime.now().toString().substring(0, 16);
    await db.insert('learning_resources', {
      'admin_id': adminId,
      'title': 'Introduction to Cybersecurity Basics',
      'author': 'Open Education Consortium',
      'category': 'Cybersecurity',
      'description': 'Free foundational guide to network security, hashing, and safe computing.',
      'resource_url': '',
      'created_at': now,
    });
    await db.insert('learning_resources', {
      'admin_id': adminId,
      'title': 'Effective University Study Skills',
      'author': 'UN SDG 4 Open Library',
      'category': 'Study Tips',
      'description': 'Practical time-management techniques to improve GPA and reduce burnout.',
      'resource_url': '',
      'created_at': now,
    });
  }

  // ==================== ADMIN AUTH ====================

  Future<AdminModel?> loginAdmin(String username, String password) async {
    final db = await database;
    final hashed = hashPassword(password);
    final result = await db.query(
      'admins',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username.trim(), hashed],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return AdminModel.fromMap(result.first);
  }

  // ==================== STUDENTS CRUD ====================

  // Reuse existing student by Student ID (1 student -> many academic records)
  Future<int> getOrInsertStudent(StudentModel student) async {
    final db = await database;
    final code = student.studentCode.trim();
    final existing = await db.query(
      'students',
      where: 'student_code = ?',
      whereArgs: [code],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      final existingId = existing.first['student_id'] as int;
      await db.update(
        'students',
        {
          'name': student.name.trim(),
          'education_level': student.educationLevel,
        },
        where: 'student_id = ?',
        whereArgs: [existingId],
      );
      return existingId;
    }

    return await db.insert('students', student.toMap());
  }

  Future<int> insertStudent(StudentModel student) async {
    final db = await database;
    return await db.insert('students', student.toMap());
  }

  Future<List<StudentModel>> getAllStudents() async {
    final db = await database;
    final maps = await db.query('students', orderBy: 'student_id DESC');
    return maps.map((m) => StudentModel.fromMap(m)).toList();
  }

  // ==================== ACADEMIC RECORDS CRUD ====================

  Future<int> insertAcademicRecord(AcademicRecordModel record) async {
    final db = await database;
    return await db.insert('academic_records', record.toMap());
  }

  Future<List<AcademicRecordModel>> getAllAcademicRecords() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT ar.*, s.name AS student_name, s.student_code AS student_code, s.education_level AS education_level
      FROM academic_records ar
      INNER JOIN students s ON ar.student_id = s.student_id
      ORDER BY ar.record_id DESC
    ''');
    return maps.map((m) => AcademicRecordModel.fromMap(m)).toList();
  }

  // Look up all saved semesters for a student by Student ID (used for Past Semesters & CGPA)
  Future<List<AcademicRecordModel>> getRecordsByStudentCode(String studentCode) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT ar.*, s.name AS student_name, s.student_code AS student_code, s.education_level AS education_level
      FROM academic_records ar
      INNER JOIN students s ON ar.student_id = s.student_id
      WHERE s.student_code = ?
      ORDER BY ar.record_id DESC
    ''', [studentCode.trim()]);
    return maps.map((m) => AcademicRecordModel.fromMap(m)).toList();
  }

  // Find the saved record of a student for one semester (null if there is none)
  Future<AcademicRecordModel?> findSemesterRecord(
    String studentCode,
    String semester,
  ) async {
    final records = await getRecordsByStudentCode(studentCode);
    for (final record in records) {
      if (record.semester == semester) return record; // newest comes first
    }
    return null;
  }

  // True if this Student ID already belongs to a different student
  Future<bool> isStudentCodeTaken(String studentCode, int studentId) async {
    final db = await database;
    final result = await db.query(
      'students',
      where: 'student_code = ? AND student_id != ?',
      whereArgs: [studentCode.trim(), studentId],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  // Admin edit: save the record and the student's details together
  Future<void> updateRecordAndStudent(AcademicRecordModel record) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'students',
        {
          'name': record.studentName,
          'student_code': record.studentCode,
          'education_level': record.educationLevel,
        },
        where: 'student_id = ?',
        whereArgs: [record.studentId],
      );
      await txn.update(
        'academic_records',
        record.toMap(),
        where: 'record_id = ?',
        whereArgs: [record.recordId],
      );
    });
  }

  Future<int> updateAcademicRecord(AcademicRecordModel record) async {
    final db = await database;
    return await db.update(
      'academic_records',
      record.toMap(),
      where: 'record_id = ?',
      whereArgs: [record.recordId],
    );
  }

  // Delete a record, and also its student if that was their last record
  Future<void> deleteAcademicRecord(AcademicRecordModel record) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'academic_records',
        where: 'record_id = ?',
        whereArgs: [record.recordId],
      );
      final remaining = await txn.query(
        'academic_records',
        where: 'student_id = ?',
        whereArgs: [record.studentId],
        limit: 1,
      );
      if (remaining.isEmpty) {
        await txn.delete(
          'students',
          where: 'student_id = ?',
          whereArgs: [record.studentId],
        );
      }
    });
  }

  // ==================== LEARNING RESOURCES CRUD ====================

  Future<int> insertLearningResource(LearningResourceModel resource) async {
    final db = await database;
    return await db.insert('learning_resources', resource.toMap());
  }

  Future<List<LearningResourceModel>> getAllLearningResources() async {
    final db = await database;
    final maps = await db.query(
      'learning_resources',
      orderBy: 'resource_id DESC',
    );
    return maps.map((m) => LearningResourceModel.fromMap(m)).toList();
  }

  Future<int> updateLearningResource(LearningResourceModel resource) async {
    final db = await database;
    return await db.update(
      'learning_resources',
      resource.toMap(),
      where: 'resource_id = ?',
      whereArgs: [resource.resourceId],
    );
  }

  Future<int> deleteLearningResource(int resourceId) async {
    final db = await database;
    return await db.delete(
      'learning_resources',
      where: 'resource_id = ?',
      whereArgs: [resourceId],
    );
  }
}
