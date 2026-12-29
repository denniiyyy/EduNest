import '../models/academic_record_model.dart';

// Rules shared by the calculator and the admin dashboard,
// so both screens always give the same answer.

const List<String> educationLevels = [
  'Foundation',
  'Diploma',
  'Degree',
  'Postgraduate',
];

final List<String> semesterNames = List.generate(
  11,
  (index) => 'Semester ${index + 1}',
);

// Student ID must be 6 to 12 digits
bool isValidStudentId(String text) {
  return RegExp(r'^\d{6,12}$').hasMatch(text.trim());
}

String eligibilityForGpa(double gpa) {
  if (gpa >= 3.50) {
    return "Dean's List & Full Scholarship Eligible";
  } else if (gpa >= 3.00) {
    return 'Good Standing & Partial Aid Eligible';
  } else if (gpa >= 2.50) {
    return 'Pass - Peer Tutoring Recommended';
  } else {
    return 'Academic Support Needed';
  }
}

// Keep only the newest record of each semester. The record saved last has the
// highest record id.
List<AcademicRecordModel> newestPerSemester(List<AcademicRecordModel> records) {
  final Map<String, AcademicRecordModel> newest = {};
  for (final record in records) {
    final saved = newest[record.semester];
    if (saved == null || (record.recordId ?? 0) > (saved.recordId ?? 0)) {
      newest[record.semester] = record;
    }
  }
  return newest.values.toList();
}

// Weighted CGPA, counting each semester once
double computeCgpa(List<AcademicRecordModel> records) {
  int sumCredits = 0;
  double sumPoints = 0;
  for (final record in newestPerSemester(records)) {
    sumCredits += record.totalCredits;
    sumPoints += record.calculatedGpa * record.totalCredits;
  }
  if (sumCredits == 0) return 0.0;
  return double.parse((sumPoints / sumCredits).toStringAsFixed(2));
}
