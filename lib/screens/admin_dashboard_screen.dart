import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/academic_record_model.dart';
import '../models/admin_model.dart';
import '../models/learning_resource_model.dart';
import '../services/book_api_service.dart';
import '../services/pdf_service.dart';
import '../theme/app_colors.dart';
import '../utils/academic_rules.dart';
import '../utils/link_rules.dart';
import '../widgets/safe_dialog.dart';

class AdminDashboardScreen extends StatefulWidget {
  final AdminModel admin;
  final VoidCallback onLogout;

  const AdminDashboardScreen({
    super.key,
    required this.admin,
    required this.onLogout,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _activeTab = 0; // 0 = Student Records, 1 = Learning Resources
  bool _isLoading = true;
  final TextEditingController _recordSearchController = TextEditingController();
  String _searchQuery = '';

  List<AcademicRecordModel> _records = [];
  List<LearningResourceModel> _resources = [];

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  @override
  void dispose() {
    _recordSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final records = await DatabaseHelper.instance.getAllAcademicRecords();
    final resources = await DatabaseHelper.instance.getAllLearningResources();
    if (!mounted) return;
    setState(() {
      _records = records;
      _resources = resources;
      _isLoading = false;
    });
  }

  List<AcademicRecordModel> get _filteredRecords {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _records;
    return _records.where((r) {
      final name = (r.studentName ?? '').toLowerCase();
      final code = (r.studentCode ?? '').toLowerCase();
      final sem = r.semester.toLowerCase();
      final level = (r.educationLevel ?? '').toLowerCase();
      return name.contains(q) ||
          code.contains(q) ||
          sem.contains(q) ||
          level.contains(q);
    }).toList();
  }

  Future<void> _exportSummaryPdf() async {
    if (_records.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No student records available to export yet.'),
          backgroundColor: AppColors.of(context).error,
        ),
      );
      return;
    }
    if (_filteredRecords.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No records match your search, so there is nothing to export.'),
          backgroundColor: AppColors.of(context).error,
        ),
      );
      return;
    }
    try {
      await PdfService.exportAdminSummaryPdf(
        _filteredRecords,
        isFiltered: _searchQuery.trim().isNotEmpty,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF Export failed: $e'),
          backgroundColor: AppColors.of(context).error,
        ),
      );
    }
  }

  // ==================== STUDENT RECORD UPDATE & DELETE ====================

  // Reads a GPA rounded to 2 decimals, or null if it is not from 0.00 to 4.00
  double? _parseGpa(String text) {
    final gpa = double.tryParse(text.trim());
    if (gpa == null || !(gpa >= 0 && gpa <= 4.0)) return null;
    return double.parse(gpa.toStringAsFixed(2));
  }

  Future<void> _showEditRecordDialog(AcademicRecordModel record) async {
    final nameController = TextEditingController(text: record.studentName ?? '');
    final studentIdController =
        TextEditingController(text: record.studentCode ?? '');
    final gpaController = TextEditingController(
      text: record.calculatedGpa.toStringAsFixed(2),
    );
    final hoursController = TextEditingController(
      text: record.recommendedHours.toString(),
    );
    String selectedSemester = semesterNames.contains(record.semester)
        ? record.semester
        : 'Semester 1';
    String selectedLevel = educationLevels.contains(record.educationLevel)
        ? record.educationLevel!
        : 'Degree';
    String? dialogError;

    try {
      await showDialogUntilClosed(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: Text('Update Record #${record.recordId}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Name, Student ID and education level apply to all of this student\'s semesters.',
                    style: TextStyle(fontSize: 12, color: AppColors.of(ctx).adminText),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: studentIdController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Student ID',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedLevel,
                    decoration: const InputDecoration(
                      labelText: 'Education Level',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: educationLevels
                        .map((lvl) => DropdownMenuItem(value: lvl, child: Text(lvl)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedLevel = value);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedSemester,
                    decoration: const InputDecoration(
                      labelText: 'Semester',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: semesterNames
                        .map((sem) => DropdownMenuItem(value: sem, child: Text(sem)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedSemester = value);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: gpaController,
                    // Redraw so the status below follows the new GPA
                    onChanged: (_) => setDialogState(() {}),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'GPA (0.00 - 4.00)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: hoursController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Recommended Study Hours / Week',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Eligibility Status (set from GPA)',
                      border: const OutlineInputBorder(),
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.of(ctx).mutedFill,
                    ),
                    child: Text(
                      _parseGpa(gpaController.text) == null
                          ? '-'
                          : eligibilityForGpa(_parseGpa(gpaController.text)!),
                    ),
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      dialogError!,
                      style:
                          TextStyle(color: AppColors.of(ctx).errorText, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final newName = nameController.text.trim();
                  final newStudentId = studentIdController.text.trim();
                  final newGpa = _parseGpa(gpaController.text);
                  final newHours = int.tryParse(hoursController.text.trim());

                  if (newName.isEmpty) {
                    setDialogState(
                      () => dialogError = 'Full name is required.',
                    );
                    return;
                  }
                  if (!isValidStudentId(newStudentId)) {
                    setDialogState(
                      () => dialogError =
                          'Enter a valid numeric Student ID (6-12 digits).',
                    );
                    return;
                  }
                  if (newGpa == null) {
                    setDialogState(
                      () => dialogError = 'GPA must be between 0.00 and 4.00.',
                    );
                    return;
                  }
                  if (newHours == null || newHours < 1) {
                    setDialogState(
                      () => dialogError = 'Study hours must be at least 1.',
                    );
                    return;
                  }
                  if (await DatabaseHelper.instance
                      .isStudentCodeTaken(newStudentId, record.studentId)) {
                    if (!ctx.mounted) return;
                    setDialogState(
                      () => dialogError =
                          'Student ID $newStudentId belongs to another student.',
                    );
                    return;
                  }
                  // Moving to a semester this student already has is not allowed
                  final isSemesterTaken = _records.any(
                    (r) =>
                        r.studentId == record.studentId &&
                        r.recordId != record.recordId &&
                        r.semester == selectedSemester,
                  );
                  if (selectedSemester != record.semester && isSemesterTaken) {
                    if (!ctx.mounted) return;
                    setDialogState(
                      () => dialogError =
                          '$selectedSemester is already saved for this student.',
                    );
                    return;
                  }

                  final updated = AcademicRecordModel(
                    recordId: record.recordId,
                    studentId: record.studentId,
                    studentName: newName,
                    studentCode: newStudentId,
                    educationLevel: selectedLevel,
                    semester: selectedSemester,
                    subjectsSummary: record.subjectsSummary,
                    totalSubjects: record.totalSubjects,
                    totalCredits: record.totalCredits,
                    calculatedGpa: newGpa,
                    recommendedHours: newHours,
                    eligibilityStatus: eligibilityForGpa(newGpa),
                    createdAt: record.createdAt,
                  );
                  await DatabaseHelper.instance.updateRecordAndStudent(updated);
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  await _loadAllData();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Student record updated successfully!'),
                      backgroundColor: AppColors.of(context).success,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.of(ctx).admin,
                  foregroundColor: AppColors.of(ctx).onFilled,
                ),
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      );
    } finally {
      nameController.dispose();
      studentIdController.dispose();
      gpaController.dispose();
      hoursController.dispose();
    }
  }

  Future<void> _confirmDeleteRecord(AcademicRecordModel record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Student Record'),
        content: Text(
          'Are you sure you want to delete the record for "${record.studentName ?? 'Student #${record.studentId}'}" (${record.semester})?',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && record.recordId != null) {
      await DatabaseHelper.instance.deleteAcademicRecord(record);
      await _loadAllData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Student record deleted from database.'),
          backgroundColor: AppColors.of(context).success,
        ),
      );
    }
  }

  // ==================== LEARNING RESOURCE CRUD & API IMPORT ====================

  Future<void> _showResourceDialog({LearningResourceModel? existing}) async {
    final titleController = TextEditingController(text: existing?.title ?? '');
    final authorController =
        TextEditingController(text: existing?.author ?? '');
    final categoryController =
        TextEditingController(text: existing?.category ?? 'Study Tips');
    final descController =
        TextEditingController(text: existing?.description ?? '');
    final urlController =
        TextEditingController(text: existing?.resourceUrl ?? '');
    String? dialogError;

    try {
      await showDialogUntilClosed(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: Text(
              existing == null ? 'Add Learning Resource' : 'Update Resource',
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title *',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: authorController,
                    decoration: const InputDecoration(
                      labelText: 'Author *',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Category *',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description *',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: urlController,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Link (optional)',
                      hintText: 'https://...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      dialogError!,
                      style:
                          TextStyle(color: AppColors.of(ctx).errorText, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (titleController.text.trim().isEmpty ||
                      authorController.text.trim().isEmpty ||
                      categoryController.text.trim().isEmpty ||
                      descController.text.trim().isEmpty) {
                    setDialogState(
                      () => dialogError = 'Title, Author, Category, and Description are required.',
                    );
                    return;
                  }
                  final link = urlController.text.trim();
                  if (link.isNotEmpty && !isValidWebLink(link)) {
                    setDialogState(
                      () => dialogError =
                          'Enter a full link starting with http:// or https://',
                    );
                    return;
                  }

                  if (existing == null) {
                    await DatabaseHelper.instance.insertLearningResource(
                      LearningResourceModel(
                        adminId: widget.admin.adminId ?? 1,
                        title: titleController.text.trim(),
                        author: authorController.text.trim(),
                        category: categoryController.text.trim(),
                        description: descController.text.trim(),
                        resourceUrl: link,
                        createdAt: DateTime.now().toString().substring(0, 16),
                      ),
                    );
                  } else {
                    await DatabaseHelper.instance.updateLearningResource(
                      LearningResourceModel(
                        resourceId: existing.resourceId,
                        adminId: existing.adminId,
                        title: titleController.text.trim(),
                        author: authorController.text.trim(),
                        category: categoryController.text.trim(),
                        description: descController.text.trim(),
                        resourceUrl: link,
                        createdAt: existing.createdAt,
                      ),
                    );
                  }

                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  await _loadAllData();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        existing == null
                            ? 'New resource added to database!'
                            : 'Resource updated successfully!',
                      ),
                      backgroundColor: AppColors.of(context).success,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.of(ctx).admin,
                  foregroundColor: AppColors.of(ctx).onFilled,
                ),
                child: Text(existing == null ? 'Add Resource' : 'Update'),
              ),
            ],
          ),
        ),
      );
    } finally {
      titleController.dispose();
      authorController.dispose();
      categoryController.dispose();
      descController.dispose();
      urlController.dispose();
    }
  }

  Future<void> _confirmDeleteResource(LearningResourceModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Learning Resource'),
        content: Text('Delete "${item.title}" from saved resources?'),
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && item.resourceId != null) {
      await DatabaseHelper.instance.deleteLearningResource(item.resourceId!);
      await _loadAllData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Learning resource deleted.'),
          backgroundColor: AppColors.of(context).success,
        ),
      );
    }
  }

  // Search Open Library API and import selected book (including its reader link) into SQLite
  Future<void> _showApiImportDialog() async {
    final queryController = TextEditingController(text: 'Networking');
    List<BookResource> apiBooks = [];
    bool searching = false;
    String? err;

    try {
      await showDialogUntilClosed(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            backgroundColor: AppColors.of(ctx).card,
            title: const Text('Import Book from Open Library API'),
            content: SizedBox(
              width: 340,
              height: 380,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Currently saved in SQLite: ${_resources.length} resource(s)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.of(ctx).secondaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: queryController,
                          decoration: const InputDecoration(
                            hintText: 'Search book topic...',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        onPressed: searching
                            ? null
                            : () async {
                                setDialogState(() {
                                  searching = true;
                                  err = null;
                                });
                                try {
                                  final results =
                                      await BookApiService.searchBooks(
                                    queryController.text,
                                    readableOnly: true,
                                  );
                                  // The dialog may be closed while searching
                                  if (!ctx.mounted) return;
                                  setDialogState(() {
                                    apiBooks = results;
                                    searching = false;
                                    if (results.isEmpty) {
                                      err = 'No books found for that topic.';
                                    }
                                  });
                                } catch (e) {
                                  if (!ctx.mounted) return;
                                  setDialogState(() {
                                    searching = false;
                                    err = 'API Error: $e';
                                  });
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.of(ctx).admin,
                          foregroundColor: AppColors.of(ctx).onFilled,
                        ),
                        child: const Text('Go'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (err != null)
                    Text(
                      err!,
                      style:
                          TextStyle(color: AppColors.of(ctx).errorText, fontSize: 12),
                    ),
                  Expanded(
                    child: searching
                        ? const Center(child: CircularProgressIndicator())
                        : apiBooks.isEmpty
                            ? const Center(
                                child: Text(
                                  'Tap "Go" to fetch books from Open Library API.\nImported books include an online reading link on the student Info tab.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12.5),
                                ),
                              )
                            : ListView.builder(
                                itemCount: apiBooks.length,
                                itemBuilder: (_, i) {
                                  final book = apiBooks[i];
                                  final existingIndex = _resources.indexWhere(
                                    (r) =>
                                        r.title.toLowerCase() ==
                                        book.title.toLowerCase(),
                                  );
                                  final bool isAlreadyAdded =
                                      existingIndex != -1;

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: isAlreadyAdded
                                          ? AppColors.of(ctx).successTint
                                          : AppColors.of(ctx).card,
                                      border: Border.all(
                                        color: isAlreadyAdded
                                            ? AppColors.of(ctx).successText
                                            : AppColors.of(ctx).borderLight,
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
                                                book.title,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12.5,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                book.author,
                                                style: const TextStyle(
                                                  fontSize: 11.5,
                                                ),
                                              ),
                                              if (isAlreadyAdded)
                                                Text(
                                                  'Already in Resources',
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.of(ctx).successText,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        if (isAlreadyAdded)
                                          TextButton(
                                            onPressed: () async {
                                              final resId =
                                                  _resources[existingIndex]
                                                      .resourceId;
                                              if (resId != null) {
                                                await DatabaseHelper.instance
                                                    .deleteLearningResource(
                                                  resId,
                                                );
                                                await _loadAllData();
                                                if (ctx.mounted) {
                                                  setDialogState(() {});
                                                }
                                                if (!mounted) return;
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Removed "${book.title}" from Resources.',
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  AppColors.of(ctx).errorText,
                                            ),
                                            child: const Text('Remove'),
                                          )
                                        else
                                          TextButton(
                                            onPressed: () async {
                                              await DatabaseHelper.instance
                                                  .insertLearningResource(
                                                LearningResourceModel(
                                                  adminId:
                                                      widget.admin.adminId ?? 1,
                                                  title: book.title,
                                                  author: book.author,
                                                  category: 'API Import',
                                                  description:
                                                      'Imported from Open Library API${book.firstPublishYear != null ? ' (Published ${book.firstPublishYear})' : ''}.',
                                                  resourceUrl: book.readUrl,
                                                  createdAt: DateTime.now()
                                                      .toString()
                                                      .substring(0, 16),
                                                ),
                                              );
                                              await _loadAllData();
                                              if (ctx.mounted) {
                                                setDialogState(() {});
                                              }
                                              if (!mounted) return;
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Imported "${book.title}" into Resources!',
                                                  ),
                                                  backgroundColor:
                                                      AppColors.of(context).success,
                                                ),
                                              );
                                            },
                                            child: const Text('Import'),
                                          ),
                                      ],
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
          ),
        ),
      );
    } finally {
      queryController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // the EduNest bar is the back button
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.of(context).admin,
        foregroundColor: AppColors.of(context).onFilled,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Export Summary PDF',
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _exportSummaryPdf,
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Logged out of Admin Portal.')),
              );
              widget.onLogout();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Summary Counters Row
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.of(context).adminTint,
                      border: Border.all(
                        color: AppColors.of(context).border,
                        width: 1.2,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${_records.length}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.of(context).adminText,
                          ),
                        ),
                        const Text(
                          'Student Records',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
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
                      color: AppColors.of(context).primaryTint,
                      border: Border.all(
                        color: AppColors.of(context).border,
                        width: 1.2,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${_resources.length}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.of(context).accent,
                          ),
                        ),
                        const Text(
                          'Learning Resources',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Section Switcher (Student Records vs Resources)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => _activeTab = 0),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _activeTab == 0
                          ? AppColors.of(context).admin
                          : AppColors.of(context).card,
                      foregroundColor: _activeTab == 0
                          ? AppColors.of(context).onFilled
                          : AppColors.of(context).text,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                        side: BorderSide(
                          color: AppColors.of(context).border,
                          width: 1.3,
                        ),
                      ),
                    ),
                    child: const Text('Student Records', textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => _activeTab = 1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _activeTab == 1
                          ? AppColors.of(context).admin
                          : AppColors.of(context).card,
                      foregroundColor: _activeTab == 1
                          ? AppColors.of(context).onFilled
                          : AppColors.of(context).text,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                        side: BorderSide(
                          color: AppColors.of(context).border,
                          width: 1.3,
                        ),
                      ),
                    ),
                    child: const Text('Resources'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Search Filter Box for Student Records
            if (_activeTab == 0 && _records.isNotEmpty) ...[
              TextField(
                controller: _recordSearchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: 'Search by student name, ID, or semester...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _recordSearchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.of(context).card,
                  border: const OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.of(context).border),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],

            // Data List Area
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _activeTab == 0
                      ? _buildRecordsList()
                      : _buildResourcesList(),
            ),

            // Bottom Action Bar for Resources (Add Manually or Import from API)
            if (_activeTab == 1) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showResourceDialog(),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Manual'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.of(context).text,
                        side: BorderSide(
                          color: AppColors.of(context).border,
                          width: 1.3,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showApiImportDialog,
                      icon: const Icon(Icons.cloud_download_outlined, size: 18),
                      label: const Text('Import API Book'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.of(context).primary,
                        foregroundColor: AppColors.of(context).onFilled,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                          side: BorderSide(
                            color: AppColors.of(context).border,
                            width: 1.3,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecordsList() {
    if (_records.isEmpty) {
      return const Center(
        child: Text(
          'No student records submitted yet.\nTry submitting a calculation in the Calculate tab.',
          textAlign: TextAlign.center,
        ),
      );
    }

    final filtered = _filteredRecords;
    if (filtered.isEmpty) {
      return Center(
        child: Text(
          'No student records match "$_searchQuery".',
          textAlign: TextAlign.center,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView.builder(
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final r = filtered[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.of(context).card,
              border: Border.all(color: AppColors.of(context).border, width: 1.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        r.studentName ?? 'Student #${r.studentId}',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: r.calculatedGpa >= 3.50
                            ? AppColors.of(context).successTint
                            : AppColors.of(context).adminTint,
                        border: Border.all(color: AppColors.of(context).border),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'GPA ${r.calculatedGpa.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (r.studentCode != null && r.studentCode!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'ID: ${r.studentCode}  •  ${r.educationLevel ?? 'Degree'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.of(context).secondaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  '${r.eligibilityStatus}  •  ${r.recommendedHours} hrs/wk',
                  style: const TextStyle(fontSize: 12.5),
                ),
                Text(
                  '${r.semester}  |  Subjects: ${r.totalSubjects}  |  Credits: ${r.totalCredits}  |  ${r.createdAt}',
                  style: TextStyle(fontSize: 11.5, color: AppColors.of(context).secondaryText),
                ),
                _buildSubjectsSection(r),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showEditRecordDialog(r),
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.of(context).text,
                          side: BorderSide(color: AppColors.of(context).border),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmDeleteRecord(r),
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Delete'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.of(context).errorText,
                          side: BorderSide(color: AppColors.of(context).errorText),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Expandable list of the subjects, credits and grades the student entered
  Widget _buildSubjectsSection(AcademicRecordModel record) {
    final subjectLines = record.subjectsSummary
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();

    return Material(
      type: MaterialType.transparency,
      child: ExpansionTile(
        // The key remembers which cards are open while scrolling
        key: PageStorageKey('subjects-${record.recordId}'),
        title: Text(
          'View subjects',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.of(context).adminText,
          ),
        ),
        dense: true,
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 4),
        shape: const Border(),
        expandedAlignment: Alignment.centerLeft,
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: subjectLines.isEmpty
            ? const [
                Text(
                  'No subject details were saved for this record.',
                  style: TextStyle(fontSize: 12.5),
                ),
              ]
            : [
                for (final line in subjectLines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(line, style: const TextStyle(fontSize: 12.5)),
                  ),
              ],
      ),
    );
  }

  Widget _buildResourcesList() {
    if (_resources.isEmpty) {
      return const Center(
        child: Text('No learning resources yet. Add one below.'),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView.builder(
        itemCount: _resources.length,
        itemBuilder: (context, index) {
          final item = _resources[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.of(context).card,
              border: Border.all(color: AppColors.of(context).border, width: 1.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.author}  •  [${item.category}]',
                  style: TextStyle(fontSize: 12, color: AppColors.of(context).secondaryText),
                ),
                const SizedBox(height: 4),
                Text(item.description, style: const TextStyle(fontSize: 12.5)),
                if (item.resourceUrl.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Link: ${item.resourceUrl}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.of(context).adminText,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showResourceDialog(existing: item),
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.of(context).text,
                          side: BorderSide(color: AppColors.of(context).border),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmDeleteResource(item),
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Delete'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.of(context).errorText,
                          side: BorderSide(color: AppColors.of(context).errorText),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
