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
    _database = await _initDB('edureach_sdg4.db');
    return _database!;
  }

  /// Hash password using SHA-256 (basic security practice for admin login)
  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        // Enable SQLite foreign key constraints
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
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
        email TEXT NOT NULL,
        education_level TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Table 3: academic_records (FK -> students)
    await db.execute('''
      CREATE TABLE academic_records (
        record_id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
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
    final now = DateTime.now().toIso8601String();
    await db.insert('learning_resources', {
      'admin_id': adminId,
      'title': 'Introduction to Cybersecurity Basics',
      'author': 'Open Education Consortium',
      'category': 'Cybersecurity',
      'description': 'Free foundational guide to network security, hashing, and safe computing.',
      'created_at': now,
    });
    await db.insert('learning_resources', {
      'admin_id': adminId,
      'title': 'Effective University Study Skills',
      'author': 'UN SDG 4 Open Library',
      'category': 'Study Tips',
      'description': 'Practical time-management techniques to improve GPA and reduce burnout.',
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
      SELECT ar.*, s.name AS student_name
      FROM academic_records ar
      INNER JOIN students s ON ar.student_id = s.student_id
      ORDER BY ar.record_id DESC
    ''');
    return maps.map((m) => AcademicRecordModel.fromMap(m)).toList();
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

  Future<int> deleteAcademicRecord(int recordId) async {
    final db = await database;
    return await db.delete(
      'academic_records',
      where: 'record_id = ?',
      whereArgs: [recordId],
    );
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
