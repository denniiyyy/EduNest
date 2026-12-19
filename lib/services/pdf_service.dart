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
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'SDG 4 Quality Education - Student Academic Report',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.Divider(),
            pw.SizedBox(height: 12),
            pw.Text('Student Name: $studentName'),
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
              text: 'Calculated GPA: ${record.calculatedGpa.toStringAsFixed(2)}',
            ),
            pw.Bullet(
              text: 'Recommended Study Hours / Week: ${record.recommendedHours} hrs',
            ),
            pw.Bullet(
              text: 'Scholarship / Aid Eligibility: ${record.eligibilityStatus}',
            ),
          ],
        ),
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
            'Admin Summary Report - All Student Records',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: ['ID', 'Student', 'Semester', 'Subjects', 'GPA', 'Study Hrs', 'Status'],
            data: records
                .map(
                  (r) => [
                    '${r.recordId ?? '-'}',
                    r.studentName ?? 'Student #${r.studentId}',
                    r.semester,
                    '${r.totalSubjects}',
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
