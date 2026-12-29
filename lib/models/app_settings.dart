import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Patterns that can be shown behind the student pages
enum BackgroundPattern { none, geometry, circlesAndStripes, circuit }

// The student's choices from the Settings page, kept on this phone.
// Screens that listen to this class update as soon as something changes.
// Never put the admin password or login session here.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  ThemeMode themeMode = ThemeMode.light;
  bool largeText = false;
  BackgroundPattern background = BackgroundPattern.geometry;

  // My details. An empty text means "not saved".
  String name = '';
  String studentId = '';
  String educationLevel = '';

  // Called before the app is drawn, so it opens in the right theme
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == prefs.getString('themeMode'),
      orElse: () => ThemeMode.light,
    );
    largeText = prefs.getBool('largeText') ?? false;
    background = BackgroundPattern.values.firstWhere(
      (pattern) => pattern.name == prefs.getString('background'),
      orElse: () => BackgroundPattern.geometry,
    );
    name = prefs.getString('name') ?? '';
    studentId = prefs.getString('studentId') ?? '';
    educationLevel = prefs.getString('educationLevel') ?? '';
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', mode.name);
  }

  Future<void> setLargeText(bool isLarge) async {
    largeText = isLarge;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('largeText', isLarge);
  }

  Future<void> setBackground(BackgroundPattern pattern) async {
    background = pattern;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('background', pattern.name);
  }

  Future<void> saveDetails({
    required String name,
    required String studentId,
    required String educationLevel,
  }) async {
    this.name = name;
    this.studentId = studentId;
    this.educationLevel = educationLevel;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', name);
    await prefs.setString('studentId', studentId);
    await prefs.setString('educationLevel', educationLevel);
  }

  Future<void> clearDetails() {
    return saveDetails(name: '', studentId: '', educationLevel: '');
  }
}
