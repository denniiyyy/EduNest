import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/academic_record_model.dart';

class PdfService {
  // Export a single student's GPA and study plan report as PDF
  static Future<void> exportStudentResultPdf({
    required String studentName,
    required String educationLevel,
    required AcademicRecordModel record,
    double? overallCgpa,
    int semesterCount = 1,
  }) async {
    final pdf = pw.Document();
    final subjectLines = record.subjectsSummary
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            'EduNest - Student Academic Report',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.Divider(),
          pw.SizedBox(height: 10),
          pw.Text('Student Name: $studentName'),
          if (record.studentCode != null && record.studentCode!.isNotEmpty)
            pw.Text('Student ID: ${record.studentCode}'),
          pw.Text('Education Level: $educationLevel'),
          pw.Text('Semester: ${record.semester}'),
          pw.Text('Date Generated: ${record.createdAt}'),
          pw.SizedBox(height: 16),
          pw.Text(
            'Calculation Summary',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Bullet(text: 'Total Subjects: ${record.totalSubjects}'),
          pw.Bullet(text: 'Total Credit Hours: ${record.totalCredits}'),
          pw.Bullet(
            text: 'Semester GPA: ${record.calculatedGpa.toStringAsFixed(2)} / 4.00',
          ),
          if (overallCgpa != null)
            pw.Bullet(
              text:
                  'Overall CGPA: ${overallCgpa.toStringAsFixed(2)} / 4.00 ($semesterCount saved semester(s))',
            ),
          pw.Bullet(
            text: 'Recommended Study Hours / Week: ${record.recommendedHours} hrs',
          ),
          pw.Bullet(
            text: 'Scholarship / Aid Eligibility: ${record.eligibilityStatus}',
          ),
          if (subjectLines.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text(
              'Subjects & Grades Breakdown',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            ...subjectLines.map((line) => pw.Bullet(text: line)),
          ],
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  static String adminReportTitle({required bool isFiltered}) {
    return isFiltered
        ? 'EduNest Admin Summary Report - Filtered Student Records'
        : 'EduNest Admin Summary Report - All Student Records';
  }

  // Export the given student records into a summary PDF table
  static Future<void> exportAdminSummaryPdf(
    List<AcademicRecordModel> records, {
    required bool isFiltered,
  }) async {
    final pdf = buildAdminSummaryPdf(records, isFiltered: isFiltered);
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  static pw.Document buildAdminSummaryPdf(
    List<AcademicRecordModel> records, {
    required bool isFiltered,
  }) {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            adminReportTitle(isFiltered: isFiltered),
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: const pw.TextStyle(fontSize: 10),
            // Fixed widths keep short values on one line. Student name and
            // status share the space that is left.
            columnWidths: const {
              0: pw.FixedColumnWidth(80), // Student ID
              1: pw.FlexColumnWidth(),
              2: pw.FixedColumnWidth(74), // Level
              3: pw.FixedColumnWidth(68), // Semester
              4: pw.FixedColumnWidth(36), // GPA
              5: pw.FixedColumnWidth(40), // Study Hrs
              6: pw.FlexColumnWidth(),
            },
            headers: [
              'Student ID',
              'Student',
              'Level',
              'Semester',
              'GPA',
              'Study Hrs',
              'Status',
            ],
            data: records
                .map(
                  (r) => [
                    (r.studentCode != null && r.studentCode!.isNotEmpty)
                        ? r.studentCode!
                        : '#${r.recordId ?? '-'}',
                    r.studentName ?? 'Student #${r.studentId}',
                    r.educationLevel ?? '-',
                    r.semester,
                    r.calculatedGpa.toStringAsFixed(2),
                    '${r.recommendedHours}',
                    r.eligibilityStatus,
                  ],
                )
                .toList(),
          ),
        ],
      ),
    );

    return pdf;
  }
}
