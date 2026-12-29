import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../models/app_settings.dart';
import '../theme/app_colors.dart';
import '../utils/academic_rules.dart';
import '../widgets/edunest_logo.dart';
import '../widgets/gradient_bar.dart';
import '../widgets/outlined_input.dart';
import '../widgets/pattern_background.dart';

// Full-screen page for everyone, opened from the top bar on the Info page
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AppSettings _settings = AppSettings.instance;
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: _settings.name);
  late final _studentIdController =
      TextEditingController(text: _settings.studentId);
  late String _educationLevel = _settings.educationLevel;
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studentIdController.dispose();
    super.dispose();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _version = info.version);
  }

  Future<void> _saveDetails() async {
    if (!_formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    await _settings.saveDetails(
      name: _nameController.text.trim(),
      studentId: _studentIdController.text.trim(),
      educationLevel: _educationLevel,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('My details saved.'),
        backgroundColor: AppColors.of(context).success,
      ),
    );
  }

  Future<void> _clearDetails() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _formKey.currentState!.reset(); // Clears old error messages
    _nameController.clear();
    _studentIdController.clear();
    setState(() => _educationLevel = '');
    await _settings.clearDetails();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('My details cleared.')),
    );
  }

  // White box with a heading, used for each part of the page
  Widget _buildSection(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: AppColors.of(context).card,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.of(context).border, width: 1.2),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoice<T>(T value, String label, {Widget? preview}) {
    return RadioListTile<T>(
      value: value,
      title: Text(label, style: const TextStyle(fontSize: 14)),
      secondary: preview,
      activeColor: AppColors.of(context).accent,
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildAppearance() {
    return _buildSection('Appearance', [
      RadioGroup<ThemeMode>(
        groupValue: _settings.themeMode,
        onChanged: (mode) => _settings.setThemeMode(mode!),
        child: Column(
          children: [
            _buildChoice(ThemeMode.light, 'Light'),
            _buildChoice(ThemeMode.dark, 'Dark'),
            _buildChoice(ThemeMode.system, 'Use phone setting'),
          ],
        ),
      ),
    ]);
  }

  Widget _buildTextSize() {
    return _buildSection('Text size', [
      RadioGroup<bool>(
        groupValue: _settings.largeText,
        onChanged: (isLarge) => _settings.setLargeText(isLarge!),
        child: Column(
          children: [
            _buildChoice(false, 'Normal'),
            _buildChoice(true, 'Large'),
          ],
        ),
      ),
    ]);
  }

  // Small box that shows what the pattern looks like
  Widget _buildPreview(BackgroundPattern pattern) {
    return Container(
      width: 56,
      height: 40,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4)),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: AppColors.of(context).borderLight),
        borderRadius: BorderRadius.circular(4),
      ),
      child: CustomPaint(painter: PatternPainter.of(context, pattern)),
    );
  }

  Widget _buildBackground() {
    const labels = {
      BackgroundPattern.none: 'None',
      BackgroundPattern.geometry: 'Geometry',
      BackgroundPattern.circlesAndStripes: 'Circles and Stripes',
      BackgroundPattern.circuit: 'Circuit',
    };
    return _buildSection('Background', [
      RadioGroup<BackgroundPattern>(
        groupValue: _settings.background,
        onChanged: (pattern) => _settings.setBackground(pattern!),
        child: Column(
          children: [
            for (final pattern in BackgroundPattern.values)
              _buildChoice(
                pattern,
                labels[pattern]!,
                preview: _buildPreview(pattern),
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildMyDetails() {
    return _buildSection('My details', [
      Text(
        'Optional. These fill in the calculator for you. Saved on this phone only.',
        style: TextStyle(
          fontSize: 12.5,
          color: AppColors.of(context).secondaryText,
        ),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _nameController,
        decoration:
            outlinedInput(context, 'Full Name', hint: 'e.g. Ali Bin Ahmad'),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _studentIdController,
        keyboardType: TextInputType.number,
        decoration:
            outlinedInput(context, 'Student ID', hint: 'e.g. 52213124001'),
        validator: (value) {
          final studentCode = value?.trim() ?? '';
          if (studentCode.isNotEmpty && !isValidStudentId(studentCode)) {
            return 'Enter a valid numeric Student ID (6-12 digits).';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        initialValue: _educationLevel,
        decoration: outlinedInput(context, 'Education Level'),
        items: [
          const DropdownMenuItem(value: '', child: Text('Not set')),
          ...educationLevels
              .map((lvl) => DropdownMenuItem(value: lvl, child: Text(lvl))),
        ],
        onChanged: (value) {
          if (value != null) setState(() => _educationLevel = value);
        },
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _clearDetails,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.of(context).text,
                side: BorderSide(color: AppColors.of(context).border),
              ),
              child: const Text('Clear'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: _saveDetails,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.of(context).primary,
                foregroundColor: AppColors.of(context).onFilled,
              ),
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    ]);
  }

  Widget _buildAbout() {
    return _buildSection('About EduNest', [
      Row(
        children: [
          const EduNestLogo(size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'EduNest\nVersion $_version',
              style: const TextStyle(fontWeight: FontWeight.w600, height: 1.4),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      const Text(
        'EduNest supports SDG 4 Quality Education by helping students plan their studies and find free books.',
        style: TextStyle(fontSize: 13, height: 1.4),
      ),
      const SizedBox(height: 6),
      Text(
        'Book data comes from Open Library.',
        style: TextStyle(
          fontSize: 12.5,
          color: AppColors.of(context).secondaryText,
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        flexibleSpace: const GradientBar(),
        backgroundColor: AppColors.of(context).gradientEdge,
        foregroundColor: AppColors.of(context).onFilled,
        elevation: 0,
      ),
      body: PatternBackground(
        child: Form(
          key: _formKey,
          child: ListenableBuilder(
            listenable: _settings,
            builder: (context, _) => SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildAppearance(),
                    _buildTextSize(),
                    _buildBackground(),
                    _buildMyDetails(),
                    _buildAbout(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
