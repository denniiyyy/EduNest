import 'package:edureach_app/models/academic_record_model.dart';
import 'package:edureach_app/services/pdf_service.dart';
import 'package:edureach_app/utils/academic_rules.dart';
import 'package:edureach_app/utils/link_rules.dart';
import 'package:flutter_test/flutter_test.dart';

AcademicRecordModel _record(int id, String semester, double gpa, int credits) {
  return AcademicRecordModel(
    recordId: id,
    studentId: 1,
    semester: semester,
    totalSubjects: 1,
    totalCredits: credits,
    calculatedGpa: gpa,
    recommendedHours: 6,
    eligibilityStatus: '',
    createdAt: '',
  );
}

void main() {
  test('Eligibility changes at 3.50, 3.00 and 2.50', () {
    expect(eligibilityForGpa(3.50), contains("Dean's List"));
    expect(eligibilityForGpa(3.49), contains('Good Standing'));
    expect(eligibilityForGpa(3.00), contains('Good Standing'));
    expect(eligibilityForGpa(2.99), contains('Peer Tutoring'));
    expect(eligibilityForGpa(2.50), contains('Peer Tutoring'));
    expect(eligibilityForGpa(2.49), 'Academic Support Needed');
  });

  test('CGPA counts only the newest record of each semester', () {
    final records = [
      _record(3, 'Semester 1', 4.0, 3),
      _record(1, 'Semester 1', 1.0, 3), // old duplicate
      _record(2, 'Semester 2', 3.0, 1),
    ];
    // (4.0 x 3 + 3.0 x 1) / 4
    expect(computeCgpa(records), 3.75);
    expect(computeCgpa(records.reversed.toList()), 3.75);
    expect(newestPerSemester(records).length, 2);
    expect(computeCgpa([]), 0.0);
  });

  test('Student ID must be 6 to 12 digits', () {
    expect(isValidStudentId('52213124001'), isTrue);
    expect(isValidStudentId('12345'), isFalse);
    expect(isValidStudentId('1234567890123'), isFalse);
    expect(isValidStudentId('ali@mail.com'), isFalse);
    expect(isValidStudentId(''), isFalse);
  });

  test('Only complete http and https links are accepted', () {
    expect(isValidWebLink('https://openlibrary.org/works/OL1W'), isTrue);
    expect(isValidWebLink('http://example.com'), isTrue);
    expect(isValidWebLink('example.com'), isFalse);
    expect(isValidWebLink('ftp://example.com'), isFalse);
    expect(isValidWebLink('javascript:alert(1)'), isFalse);
    expect(isValidWebLink('https://'), isFalse);
    expect(isValidWebLink('https://my site.com'), isFalse);
  });

  test('PDF title says when the list is filtered', () {
    expect(
      PdfService.adminReportTitle(isFiltered: true),
      contains('Filtered Student Records'),
    );
    expect(
      PdfService.adminReportTitle(isFiltered: false),
      contains('All Student Records'),
    );
  });
}
