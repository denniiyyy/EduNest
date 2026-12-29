import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/academic_record_model.dart';
import '../models/app_settings.dart';
import '../models/student_model.dart';
import '../theme/app_colors.dart';
import '../utils/academic_rules.dart';
import '../widgets/gradient_bar.dart';
import '../widgets/outlined_input.dart';
import '../widgets/pattern_background.dart';
import '../widgets/safe_dialog.dart';
import 'result_screen.dart';

class _SubjectRowInput {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController creditController = TextEditingController(text: '3');
  String grade = 'A';

  void dispose() {
    nameController.dispose();
    creditController.dispose();
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _studentIdController = TextEditingController();

  String _educationLevel = 'Degree';
  String _semester = 'Semester 1';

  // Full 4.00 university grading scale (including C- and D+)
  static const Map<String, double> _gradePoints = {
    'A': 4.00,
    'A-': 3.67,
    'B+': 3.33,
    'B': 3.00,
    'B-': 2.67,
    'C+': 2.33,
    'C': 2.00,
    'C-': 1.67,
    'D+': 1.33,
    'D': 1.00,
    'F': 0.00,
  };

  final List<_SubjectRowInput> _subjects = [];

  // What My details last put in the form, used to tell if it was changed
  String _filledName = '';
  String _filledStudentId = '';
  String _filledLevel = 'Degree';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _subjects.add(_SubjectRowInput());
    _subjects.add(_SubjectRowInput());
    _fillMyDetails();
    AppSettings.instance.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    AppSettings.instance.removeListener(_onSettingsChanged);
    _nameController.dispose();
    _studentIdController.dispose();
    for (final s in _subjects) {
      s.dispose();
    }
    super.dispose();
  }

  void _addSubject() {
    setState(() {
      _subjects.add(_SubjectRowInput());
    });
  }

  void _removeSubject(int index) {
    if (_subjects.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('At least 1 subject is required for calculation.'),
          backgroundColor: AppColors.of(context).error,
        ),
      );
      return;
    }
    setState(() {
      _subjects[index].dispose();
      _subjects.removeAt(index);
    });
  }

  // Start a form with the student's saved details, if there are any
  void _fillMyDetails() {
    final settings = AppSettings.instance;
    _filledName = settings.name;
    _filledStudentId = settings.studentId;
    _filledLevel =
        settings.educationLevel.isEmpty ? 'Degree' : settings.educationLevel;
    _nameController.text = _filledName;
    _studentIdController.text = _filledStudentId;
    _educationLevel = _filledLevel;
  }

  // My details may have changed. Never overwrite what the student typed.
  void _onSettingsChanged() {
    if (_isUntouched) setState(_fillMyDetails);
  }

  void _resetForm() {
    _formKey.currentState?.reset(); // Clears old error messages
    for (final s in _subjects) {
      s.dispose();
    }
    setState(() {
      _fillMyDetails();
      _semester = 'Semester 1';
      _subjects
        ..clear()
        ..add(_SubjectRowInput())
        ..add(_SubjectRowInput());
    });
  }

  // True when nothing was changed since the form was filled with the
  // default values and the saved details
  bool get _isUntouched =>
      _nameController.text == _filledName &&
      _studentIdController.text == _filledStudentId &&
      _educationLevel == _filledLevel &&
      _semester == 'Semester 1' &&
      _subjects.length == 2 &&
      _subjects.every((s) =>
          s.nameController.text.isEmpty &&
          s.creditController.text == '3' &&
          s.grade == 'A');

  // Ask first, because a reset removes everything the student typed
  Future<void> _confirmReset() async {
    if (_isUntouched) {
      _resetForm();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The form is already empty.')),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Form?'),
        content: const Text(
          'This will clear your details and all subjects. Saved semesters are not affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.of(ctx).error,
              foregroundColor: AppColors.of(ctx).onFilled,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _resetForm();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Form has been reset.')),
    );
  }

  Future<bool> _confirmReplace() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Semester Already Saved'),
        content: Text('$_semester is already saved. Replace it?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.of(ctx).primary,
              foregroundColor: AppColors.of(ctx).onFilled,
            ),
            child: const Text('Replace'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _calculateAndSave() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fix the highlighted errors before calculating.'),
          backgroundColor: AppColors.of(context).error,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Ask before replacing a semester this student has already saved
      final existing = await DatabaseHelper.instance.findSemesterRecord(
        _studentIdController.text,
        _semester,
      );
      if (!mounted) return;
      if (existing != null && !await _confirmReplace()) return;

      int totalCredits = 0;
      double totalQualityPoints = 0;
      final List<String> subjectLines = [];

      for (final row in _subjects) {
        final subjectName = row.nameController.text.trim();
        final credits = int.parse(row.creditController.text.trim());
        final point = _gradePoints[row.grade] ?? 0.0;
        totalCredits += credits;
        totalQualityPoints += (point * credits);
        subjectLines.add(
          '$subjectName | $credits Cr | ${row.grade} (${point.toStringAsFixed(2)})',
        );
      }

      final double gpa =
          totalCredits > 0 ? totalQualityPoints / totalCredits : 0.0;
      final double roundedGpa = double.parse(gpa.toStringAsFixed(2));
      int recommendedHours = totalCredits * 2;
      if (gpa < 3.00) {
        recommendedHours += 4;
      }
      final String eligibility = eligibilityForGpa(roundedGpa);
      final String timestamp = DateTime.now().toString().substring(0, 16);
      final String subjectsSummary = subjectLines.join('\n');

      // 1. Reuse existing student by Student ID or insert new row
      final student = StudentModel(
        name: _nameController.text.trim(),
        studentCode: _studentIdController.text.trim(),
        educationLevel: _educationLevel,
        createdAt: timestamp,
      );
      final studentId =
          await DatabaseHelper.instance.getOrInsertStudent(student);

      // 2. Save the result into SQLite `academic_records` table
      final record = AcademicRecordModel(
        recordId: existing?.recordId,
        studentId: studentId,
        studentName: student.name,
        studentCode: student.studentCode,
        educationLevel: student.educationLevel,
        semester: _semester,
        subjectsSummary: subjectsSummary,
        totalSubjects: _subjects.length,
        totalCredits: totalCredits,
        calculatedGpa: roundedGpa,
        recommendedHours: recommendedHours,
        eligibilityStatus: eligibility,
        createdAt: timestamp,
      );
      int? recordId = existing?.recordId;
      if (recordId == null) {
        recordId = await DatabaseHelper.instance.insertAcademicRecord(record);
      } else {
        await DatabaseHelper.instance.updateAcademicRecord(record);
      }

      final savedRecord = AcademicRecordModel(
        recordId: recordId,
        studentId: studentId,
        studentName: student.name,
        studentCode: student.studentCode,
        educationLevel: student.educationLevel,
        semester: record.semester,
        subjectsSummary: record.subjectsSummary,
        totalSubjects: record.totalSubjects,
        totalCredits: record.totalCredits,
        calculatedGpa: record.calculatedGpa,
        recommendedHours: record.recommendedHours,
        eligibilityStatus: record.eligibilityStatus,
        createdAt: record.createdAt,
      );

      // 3. Look up all saved semesters for this student to compute overall CGPA
      final allStudentRecords = await DatabaseHelper.instance
          .getRecordsByStudentCode(student.studentCode);
      final double overallCgpa = computeCgpa(allStudentRecords);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Calculation completed and saved to SQLite database!'),
          backgroundColor: AppColors.of(context).success,
        ),
      );

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            studentName: student.name,
            educationLevel: student.educationLevel,
            record: savedRecord,
            overallCgpa: overallCgpa,
            semesterCount: newestPerSemester(allStudentRecords).length,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving calculation: $e'),
          backgroundColor: AppColors.of(context).error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // Popup dialog for students to check their saved past semesters and overall CGPA
  Future<void> _showStudentHistoryDialog() async {
    final lookupIdController =
        TextEditingController(text: _studentIdController.text.trim());
    List<AcademicRecordModel> foundRecords = [];
    bool searched = false;
    String? errorText;

    try {
      await showDialogUntilClosed(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) {
            final double cgpa = computeCgpa(foundRecords);
            final int totalCr = foundRecords.fold(
              0,
              (sum, item) => sum + item.totalCredits,
            );

            return AlertDialog(
              backgroundColor: AppColors.of(ctx).card,
              title: const Text('My Saved Semesters & CGPA'),
              content: SizedBox(
                width: 340,
                height: 390,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: lookupIdController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'Enter Student ID (e.g. 52213124001)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton(
                          onPressed: () async {
                            final studentCode = lookupIdController.text.trim();
                            if (!isValidStudentId(studentCode)) {
                              setDialogState(() {
                                errorText =
                                    'Please enter a valid numeric Student ID (6-12 digits).';
                                foundRecords = [];
                                searched = true;
                              });
                              return;
                            }
                            final rows = await DatabaseHelper.instance
                                .getRecordsByStudentCode(studentCode);
                            // The dialog may be closed while loading
                            if (!ctx.mounted) return;
                            setDialogState(() {
                              foundRecords = newestPerSemester(rows);
                              searched = true;
                              errorText = rows.isEmpty
                                  ? 'No saved records found for Student ID "$studentCode".'
                                  : null;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.of(ctx).admin,
                            foregroundColor: AppColors.of(ctx).onFilled,
                          ),
                          child: const Text('Check'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (errorText != null)
                      Text(
                        errorText!,
                        style: TextStyle(
                          color: AppColors.of(ctx).errorText,
                          fontSize: 12.5,
                        ),
                      ),
                    if (foundRecords.isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: AppColors.of(ctx).successTint,
                          border: Border.all(color: AppColors.of(ctx).successText),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          'Overall CGPA: ${cgpa.toStringAsFixed(2)} / 4.00\n(${foundRecords.length} record(s) • $totalCr total credits)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.of(ctx).successText,
                          ),
                        ),
                      ),
                    ],
                    Expanded(
                      child: !searched
                          ? const Center(
                              child: Text(
                                'Enter your Student ID and tap "Check" to view your saved semester results and overall CGPA.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12.5),
                              ),
                            )
                          : ListView.builder(
                              itemCount: foundRecords.length,
                              itemBuilder: (_, i) {
                                final r = foundRecords[i];
                                return InkWell(
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ResultScreen(
                                          studentName:
                                              r.studentName ?? 'Student',
                                          educationLevel:
                                              r.educationLevel ?? 'Degree',
                                          record: r,
                                          overallCgpa: cgpa,
                                          semesterCount: foundRecords.length,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.of(ctx).card,
                                      border: Border.all(
                                        color: AppColors.of(ctx).border,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${r.semester} — GPA ${r.calculatedGpa.toStringAsFixed(2)}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              Text(
                                                '${r.totalSubjects} subjects • ${r.totalCredits} credits • ${r.createdAt}',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: AppColors.of(ctx).secondaryText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      lookupIdController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GPA & Study Calculator'),
        flexibleSpace: const GradientBar(),
        backgroundColor: AppColors.of(context).gradientEdge,
        foregroundColor: AppColors.of(context).onFilled,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _confirmReset,
            icon: Icon(Icons.refresh, color: AppColors.of(context).onFilled, size: 18),
            label: Text('Reset', style: TextStyle(color: AppColors.of(context).onFilled)),
          ),
        ],
      ),
      body: PatternBackground(
        child: Form(
          key: _formKey,
          // A ListView removes fields that are scrolled far away, and the form then
          // skips checking them. A Column keeps every field so all are checked.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Check Saved Semesters & CGPA Button
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton.icon(
                    onPressed: _showStudentHistoryDialog,
                    icon: const Icon(Icons.history, size: 18),
                    label: const Text(
                      'View My Saved Semesters & CGPA',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.of(context).adminTint,
                      foregroundColor: AppColors.of(context).adminText,
                      side: BorderSide(color: AppColors.of(context).adminText, width: 1.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Section 1: Student Details Box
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
                        '1. Student Details',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        decoration: outlinedInput(context, 'Full Name *', hint: 'e.g. Ali Bin Ahmad'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Full name is required.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _studentIdController,
                        keyboardType: TextInputType.number,
                        decoration: outlinedInput(
                          context,
                          'Student ID *',
                          hint: 'e.g. 52213124001',
                        ),
                        validator: (value) {
                          final studentCode = value?.trim() ?? '';
                          if (studentCode.isEmpty) {
                            return 'Student ID is required.';
                          }
                          if (!isValidStudentId(studentCode)) {
                            return 'Enter a valid numeric Student ID (6-12 digits).';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _educationLevel,
                        decoration: outlinedInput(context, 'Education Level'),
                        items: educationLevels
                            .map((lvl) => DropdownMenuItem(value: lvl, child: Text(lvl)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _educationLevel = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _semester,
                        decoration: outlinedInput(context, 'Semester'),
                        items: semesterNames
                            .map((sem) => DropdownMenuItem(value: sem, child: Text(sem)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _semester = value);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Section 2: Subjects & Grades Box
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '2. Subjects & Grades',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${_subjects.length} subject(s)',
                            style: TextStyle(fontSize: 12, color: AppColors.of(context).secondaryText),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(_subjects.length, (index) {
                        final row = _subjects[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.of(context).innerCard,
                            border: Border.all(color: AppColors.of(context).borderLight),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: row.nameController,
                                      decoration: outlinedInput(
                                        context,
                                        'Subject ${index + 1} *',
                                        hint: 'e.g. Mobile Computing',
                                      ),
                                      validator: (value) {
                                        if (value == null || value.trim().isEmpty) {
                                          return 'Enter subject name';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove Subject',
                                    icon: Icon(Icons.close, color: AppColors.of(context).errorText),
                                    onPressed: () => _removeSubject(index),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: row.creditController,
                                      keyboardType: TextInputType.number,
                                      decoration: outlinedInput(context, 'Credits (1-6) *'),
                                      validator: (value) {
                                        final parsed = int.tryParse(value?.trim() ?? '');
                                        if (parsed == null || parsed < 1 || parsed > 6) {
                                          return 'Enter 1 to 6';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      isExpanded: true, // stops large text from overflowing
                                      initialValue: row.grade,
                                      decoration: outlinedInput(context, 'Grade'),
                                      items: _gradePoints.keys
                                          .map(
                                            (g) => DropdownMenuItem(
                                              value: g,
                                              child: Text(
                                                '$g (${_gradePoints[g]!.toStringAsFixed(2)})',
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => row.grade = value);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _addSubject,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Another Subject'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.of(context).text,
                            side: BorderSide(color: AppColors.of(context).border, width: 1.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _calculateAndSave,
                    icon: _isSaving
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.of(context).onFilled,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      _isSaving ? 'Calculating & Saving...' : 'Calculate & Save Result',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.of(context).primary,
                      disabledBackgroundColor: AppColors.of(context).disabledButton,
                      foregroundColor: AppColors.of(context).onFilled,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                        side: BorderSide(color: AppColors.of(context).border, width: 1.5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
