import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../database/database_helper.dart';
import '../models/learning_resource_model.dart';
import '../theme/app_colors.dart';
import '../widgets/edunest_logo.dart';
import '../widgets/gradient_bar.dart';
import '../widgets/pattern_background.dart';

class InfoScreen extends StatefulWidget {
  // Goes up by one on every tab change and every return from the admin area
  final int refreshCount;
  final bool isAdminLoggedIn;
  final VoidCallback onStartCalculator;
  final VoidCallback onOpenAdmin;
  final VoidCallback onLogout;
  final VoidCallback onOpenSettings;

  const InfoScreen({
    super.key,
    required this.refreshCount,
    required this.isAdminLoggedIn,
    required this.onStartCalculator,
    required this.onOpenAdmin,
    required this.onLogout,
    required this.onOpenSettings,
  });

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  List<LearningResourceModel> _resources = [];
  bool _isLoading = true;
  bool _isTopBarOpen = false;

  @override
  void initState() {
    super.initState();
    _loadResources();
  }

  @override
  void didUpdateWidget(InfoScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshCount != oldWidget.refreshCount) {
      _isTopBarOpen = false;
      _loadResources();
    }
  }

  // Close the top bar first, then do what the tapped item says
  void _onTopBarItemTap(VoidCallback action) {
    setState(() => _isTopBarOpen = false);
    action();
  }

  Widget _buildLogoButton() {
    return Tooltip(
      message: _isTopBarOpen ? 'Close menu' : 'Open menu',
      child: InkWell(
        onTap: () => setState(() => _isTopBarOpen = !_isTopBarOpen),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const EduNestLogo(),
            Icon(
              _isTopBarOpen
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down,
              size: 20,
              color: AppColors.of(context).onFilled,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBarItem(IconData icon, String label, VoidCallback action) {
    return TextButton.icon(
      onPressed: () => _onTopBarItemTap(action),
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.of(context).accent,
        minimumSize: const Size(48, 48),
        alignment: Alignment.centerLeft,
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.of(context).card,
        border: Border(bottom: BorderSide(color: AppColors.of(context).border, width: 1.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.isAdminLoggedIn) ...[
            _buildTopBarItem(
              Icons.admin_panel_settings,
              'Admin Dashboard',
              widget.onOpenAdmin,
            ),
            _buildTopBarItem(Icons.logout, 'Logout', widget.onLogout),
          ] else
            _buildTopBarItem(Icons.login, 'Admin Login', widget.onOpenAdmin),
          _buildTopBarItem(Icons.settings, 'Settings', widget.onOpenSettings),
        ],
      ),
    );
  }

  Future<void> _loadResources() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getAllLearningResources();
    if (!mounted) return;
    setState(() {
      _resources = data;
      _isLoading = false;
    });
  }

  String _resolveApiBookUrl(LearningResourceModel item) {
    final trimmed = item.resourceUrl.trim();
    if (trimmed.isNotEmpty) {
      return trimmed.startsWith('http://') || trimmed.startsWith('https://')
          ? trimmed
          : 'https://$trimmed';
    }
    final query = Uri.encodeComponent('${item.title} ${item.author}'.trim());
    return 'https://openlibrary.org/search?q=$query&has_fulltext=true';
  }

  Future<void> _openResourceLink(LearningResourceModel item) async {
    final normalized = _resolveApiBookUrl(item);
    final uri = Uri.tryParse(normalized);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Invalid resource link.'),
          backgroundColor: AppColors.of(context).error,
        ),
      );
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Could not open browser for this resource.'),
            backgroundColor: AppColors.of(context).error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error opening link: $e'),
          backgroundColor: AppColors.of(context).error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 76,
        leading: _buildLogoButton(),
        titleSpacing: 4,
        title: const Text('EduNest'),
        flexibleSpace: const GradientBar(),
        backgroundColor: AppColors.of(context).gradientEdge,
        foregroundColor: AppColors.of(context).onFilled,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh Resources',
            icon: const Icon(Icons.refresh),
            onPressed: _loadResources,
          ),
        ],
      ),
      body: PatternBackground(
        child: Column(
          children: [
            // Slides down from under the AppBar when the logo is tapped
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) => SizeTransition(
                sizeFactor: animation,
                alignment: Alignment.bottomCenter,
                child: child,
              ),
              child: _isTopBarOpen ? _buildTopBar() : const SizedBox.shrink(),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadResources,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // SDG 4 Info Box
                    GradientBar(
                      radius: 1.2,
                      border: Border.all(color: AppColors.of(context).border, width: 1.5),
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.all(15.5), // 14 plus the border
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.school, color: AppColors.of(context).onFilled),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'SDG 4: Quality Education',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.of(context).onFilled,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'EduNest is a platform that helps students with their studies. It allows students to check their GPA, record their weekly study hours, see if they are eligible for scholarships, and find free textbooks. The main goal is to make education easier and more accessible for everyone.',
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.4,
                                color: AppColors.of(context).onFilled,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Quick-Start Calculator Button
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: widget.onStartCalculator,
                        icon: const Icon(Icons.calculate_outlined),
                        label: const Text(
                          'Start GPA & Study Calculator',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.of(context).primary,
                          foregroundColor: AppColors.of(context).onFilled,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: BorderSide(color: AppColors.of(context).border, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Section Title
                    Text(
                      'Saved Learning Resources (Offline SQLite)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.of(context).text,
                      ),
                    ),
                    const SizedBox(height: 10),

                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_resources.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.of(context).card,
                          border: Border.all(color: AppColors.of(context).borderLight),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'No learning resources available yet. Admins can add resources in the Admin Portal.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      ..._resources.map(
                        (item) => Container(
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
                                      item.title,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.of(context).adminTint,
                                      border: Border.all(color: AppColors.of(context).adminText),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      item.category,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.of(context).adminText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'By ${item.author}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.of(context).secondaryText,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.description,
                                style: const TextStyle(fontSize: 13),
                              ),
                              if (item.resourceUrl.trim().isNotEmpty ||
                                item.category == 'API Import') ...[
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: OutlinedButton.icon(
                                    onPressed: () => _openResourceLink(item),
                                    icon: const Icon(Icons.open_in_new, size: 15),
                                    label: const Text(
                                      'Read / Open Link',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.of(context).adminText,
                                      side: BorderSide(color: AppColors.of(context).adminText),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
