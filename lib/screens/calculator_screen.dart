import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/academic_record_model.dart';
import '../models/student_model.dart';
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
  final _emailController = TextEditingController();

  String _educationLevel = 'Degree';
  final List<String> _levels = const [
    'Foundation',
    'Diploma',
    'Degree',
    'Postgraduate',
  ];

  String _semester = 'Semester 1';
  final List<String> _semesters = List.generate(
    11,
    (index) => 'Semester ${index + 1}',
  );

  static const Map<String, double> _gradePoints = {
    'A': 4.00,
    'A-': 3.67,
    'B+': 3.33,
    'B': 3.00,
    'B-': 2.67,
    'C+': 2.33,
    'C': 2.00,
    'D': 1.00,
    'F': 0.00,
  };

  final List<_SubjectRowInput> _subjects = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _subjects.add(_SubjectRowInput());
    _subjects.add(_SubjectRowInput());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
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
        const SnackBar(
          content: Text('At least 1 subject is required for calculation.'),
          backgroundColor: Color(0xFFA61C1C),
        ),
      );
      return;
    }
    setState(() {
      _subjects[index].dispose();
      _subjects.removeAt(index);
    });
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _emailController.clear();
    for (final s in _subjects) {
      s.dispose();
    }
    setState(() {
      _educationLevel = 'Degree';
      _semester = 'Semester 1';
      _subjects
        ..clear()
        ..add(_SubjectRowInput())
        ..add(_SubjectRowInput());
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Form has been reset.')),
    );
  }

  String _determineEligibility(double gpa) {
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

  Future<void> _calculateAndSave() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the highlighted errors before calculating.'),
          backgroundColor: Color(0xFFA61C1C),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      int totalCredits = 0;
      double totalQualityPoints = 0;

      for (final row in _subjects) {
        final credits = int.parse(row.creditController.text.trim());
        final point = _gradePoints[row.grade] ?? 0.0;
        totalCredits += credits;
        totalQualityPoints += (point * credits);
      }

      final double gpa = totalCredits > 0 ? totalQualityPoints / totalCredits : 0.0;
      int recommendedHours = totalCredits * 2;
      if (gpa < 3.00) {
        recommendedHours += 4;
      }
      final String eligibility = _determineEligibility(gpa);
      final String timestamp = DateTime.now().toString().substring(0, 16);

      // 1. Reuse existing student by email or insert new row
      final student = StudentModel(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        educationLevel: _educationLevel,
        createdAt: timestamp,
      );
      final studentId = await DatabaseHelper.instance.getOrInsertStudent(student);

      // 2. Insert calculation result into SQLite `academic_records` table
      final record = AcademicRecordModel(
        studentId: studentId,
        studentName: student.name,
        semester: _semester,
        totalSubjects: _subjects.length,
        totalCredits: totalCredits,
        calculatedGpa: double.parse(gpa.toStringAsFixed(2)),
        recommendedHours: recommendedHours,
        eligibilityStatus: eligibility,
        createdAt: timestamp,
      );
      final recordId = await DatabaseHelper.instance.insertAcademicRecord(record);

      final savedRecord = AcademicRecordModel(
        recordId: recordId,
        studentId: studentId,
        studentName: student.name,
        semester: record.semester,
        totalSubjects: record.totalSubjects,
        totalCredits: record.totalCredits,
        calculatedGpa: record.calculatedGpa,
        recommendedHours: record.recommendedHours,
        eligibilityStatus: record.eligibilityStatus,
        createdAt: record.createdAt,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Calculation completed and saved to SQLite database!'),
          backgroundColor: Color(0xFF1E5631),
        ),
      );

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            studentName: student.name,
            educationLevel: student.educationLevel,
            record: savedRecord,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving calculation: $e'),
          backgroundColor: const Color(0xFFA61C1C),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  InputDecoration _outlinedInput(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      border: const OutlineInputBorder(),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF444444)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFB8333A), width: 1.8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GPA & Study Calculator'),
        backgroundColor: const Color(0xFFB8333A),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _resetForm,
            icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
            label: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Section 1: Student Details Box
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFF333333), width: 1.2),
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
                    decoration: _outlinedInput('Full Name *', hint: 'e.g. Ali Bin Ahmad'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Full name is required.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _outlinedInput('Email Address *', hint: 'e.g. ali@s.unikl.edu.my'),
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (email.isEmpty) {
                        return 'Email address is required.';
                      }
                      final emailPattern = RegExp(r'^[\w.-]+@[\w.-]+\.\w+$');
                      if (!emailPattern.hasMatch(email)) {
                        return 'Please enter a valid email address.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _educationLevel,
                    decoration: _outlinedInput('Education Level'),
                    items: _levels
                        .map((lvl) => DropdownMenuItem(value: lvl, child: Text(lvl)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _educationLevel = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _semester,
                    decoration: _outlinedInput('Semester'),
                    items: _semesters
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
                color: Colors.white,
                border: Border.all(color: const Color(0xFF333333), width: 1.2),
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
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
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
                        color: const Color(0xFFFAFAFA),
                        border: Border.all(color: Colors.grey.shade500),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: row.nameController,
                                  decoration: _outlinedInput(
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
                                icon: const Icon(Icons.close, color: Color(0xFFA61C1C)),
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
                                  decoration: _outlinedInput('Credits (1-6) *'),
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
                                  initialValue: row.grade,
                                  decoration: _outlinedInput('Grade'),
                                  items: _gradePoints.keys
                                      .map(
                                        (g) => DropdownMenuItem(
                                          value: g,
                                          child: Text('$g (${_gradePoints[g]!.toStringAsFixed(2)})'),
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
                        foregroundColor: const Color(0xFF222222),
                        side: const BorderSide(color: Color(0xFF333333), width: 1.3),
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
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(
                  _isSaving ? 'Calculating & Saving...' : 'Calculate & Save Result',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB8333A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                    side: const BorderSide(color: Color(0xFF222222), width: 1.5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
