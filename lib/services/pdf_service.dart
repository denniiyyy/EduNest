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

  // Export all student records into a summary PDF table
  static Future<void> exportAdminSummaryPdf(
    List<AcademicRecordModel> records,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            'EduNest Admin Summary Report - All Student Records',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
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

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}
