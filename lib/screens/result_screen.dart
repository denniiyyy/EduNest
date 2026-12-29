import 'package:flutter/material.dart';
import '../models/academic_record_model.dart';
import '../services/pdf_service.dart';
import '../theme/app_colors.dart';
import '../widgets/gradient_bar.dart';
import '../widgets/pattern_background.dart';

class ResultScreen extends StatelessWidget {
  final String studentName;
  final String educationLevel;
  final AcademicRecordModel record;
  final double? overallCgpa;
  final int semesterCount;

  const ResultScreen({
    super.key,
    required this.studentName,
    required this.educationLevel,
    required this.record,
    this.overallCgpa,
    this.semesterCount = 1,
  });

  String _getRecommendation(double gpa) {
    if (gpa >= 3.50) {
      return 'Great job! Keep up your good study routine and stay consistent, and consider applying for merit scholarships to support your studies.';
    } else if (gpa >= 3.00) {
      return 'You are doing well. Put a bit more focus on your tougher subjects to push your GPA above 3.50 for the Dean\'s List and more scholarship options.';
    } else if (gpa >= 2.50) {
      return 'You passed, but adding 4 extra study hours each week and studying with classmates will help improve your grades. You can look up free reference books in the Books tab to help with your revision.';
    } else {
      return 'You may need extra help with your coursework. Try talking to your lecturer or advisor, follow your weekly study hours closely, and use the free books in this app to review key topics.';
    }
  }

  Color _statusBackground(AppColors colors, double gpa) {
    if (gpa >= 3.50) return colors.successTint;
    if (gpa >= 3.00) return colors.adminTint;
    if (gpa >= 2.50) return colors.warningTint;
    return colors.errorTint;
  }

  Color _statusTextColor(AppColors colors, double gpa) {
    if (gpa >= 3.50) return colors.successText;
    if (gpa >= 3.00) return colors.adminText;
    if (gpa >= 2.50) return colors.warningText;
    return colors.errorText;
  }

  Future<void> _exportPdf(BuildContext context) async {
    try {
      await PdfService.exportStudentResultPdf(
        studentName: studentName,
        educationLevel: educationLevel,
        record: record,
        overallCgpa: overallCgpa,
        semesterCount: semesterCount,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate PDF: $e'),
          backgroundColor: AppColors.of(context).error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusBg = _statusBackground(AppColors.of(context), record.calculatedGpa);
    final statusText = _statusTextColor(AppColors.of(context), record.calculatedGpa);
    final subjectLines = record.subjectsSummary
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Result'),
        flexibleSpace: const GradientBar(),
        backgroundColor: AppColors.of(context).gradientEdge,
        foregroundColor: AppColors.of(context).onFilled,
        elevation: 0,
      ),
      body: PatternBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // GPA Highlight Box
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: statusBg,
                border: Border.all(color: AppColors.of(context).border, width: 1.5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                children: [
                  Text(
                    '$studentName ($educationLevel • ${record.semester})',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  if (record.studentCode != null &&
                      record.studentCode!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Student ID: ${record.studentCode}',
                      style: TextStyle(fontSize: 12, color: AppColors.of(context).secondaryText),
                    ),
                  ],
                  const SizedBox(height: 8),
                  const Text(
                    'SEMESTER GPA',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${record.calculatedGpa.toStringAsFixed(2)} / 4.00',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: statusText,
                    ),
                  ),
                  if (overallCgpa != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Overall CGPA: ${overallCgpa!.toStringAsFixed(2)} ($semesterCount saved semester(s))',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.of(context).card,
                      border: Border.all(color: statusText, width: 1.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      record.eligibilityStatus,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: statusText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Summary Stat Boxes
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.of(context).adminTint,
                      border: Border.all(color: AppColors.of(context).border, width: 1.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Total Credits',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${record.totalCredits} Credits',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.of(context).adminText,
                          ),
                        ),
                        Text(
                          '(${record.totalSubjects} subjects)',
                          style: TextStyle(fontSize: 11.5, color: AppColors.of(context).secondaryText),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.of(context).adminTint,
                      border: Border.all(color: AppColors.of(context).border, width: 1.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Weekly Study Plan',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${record.recommendedHours} hrs / wk',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.of(context).adminText,
                          ),
                        ),
                        Text(
                          'Recommended target',
                          style: TextStyle(fontSize: 11.5, color: AppColors.of(context).secondaryText),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Subjects & Grades Breakdown Box
            if (subjectLines.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.of(context).card,
                  border: Border.all(color: AppColors.of(context).border, width: 1.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Subjects & Grades Breakdown',
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ...subjectLines.map(
                      (line) => Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_box_outlined,
                              size: 16,
                              color: AppColors.of(context).adminText,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                line,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Study Recommendation Box
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.of(context).card,
                border: Border.all(color: AppColors.of(context).border, width: 1.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Study Recommendation',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _getRecommendation(record.calculatedGpa),
                    style: const TextStyle(fontSize: 13.5, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Saved Record ID: #${record.recordId ?? '-'}  |  Date: ${record.createdAt}',
                    style: TextStyle(fontSize: 11.5, color: AppColors.of(context).secondaryText),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Export PDF Button
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () => _exportPdf(context),
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text(
                  'Export Report as PDF',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.of(context).admin,
                  foregroundColor: AppColors.of(context).onFilled,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                    side: BorderSide(color: AppColors.of(context).border, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // New Calculation Button
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.of(context).page,
                  foregroundColor: AppColors.of(context).text,
                  side: BorderSide(color: AppColors.of(context).border, width: 1.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Back to Calculator',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
