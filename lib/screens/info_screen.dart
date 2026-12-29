import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../database/database_helper.dart';
import '../models/learning_resource_model.dart';
import '../widgets/edunest_logo.dart';

class InfoScreen extends StatefulWidget {
  // Goes up by one on every tab change and every return from the admin area
  final int refreshCount;
  final bool isAdminLoggedIn;
  final VoidCallback onStartCalculator;
  final VoidCallback onOpenAdmin;
  final VoidCallback onLogout;

  const InfoScreen({
    super.key,
    required this.refreshCount,
    required this.isAdminLoggedIn,
    required this.onStartCalculator,
    required this.onOpenAdmin,
    required this.onLogout,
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
              color: Colors.white,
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
        foregroundColor: const Color(0xFFB8333A),
        minimumSize: const Size(48, 48),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFF333333), width: 1.5)),
      ),
      child: Wrap(
        children: widget.isAdminLoggedIn
            ? [
                _buildTopBarItem(
                  Icons.admin_panel_settings,
                  'Admin Dashboard',
                  widget.onOpenAdmin,
                ),
                _buildTopBarItem(Icons.logout, 'Logout', widget.onLogout),
              ]
            : [
                _buildTopBarItem(Icons.login, 'Admin Login', widget.onOpenAdmin),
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
        const SnackBar(
          content: Text('Invalid resource link.'),
          backgroundColor: Color(0xFFA61C1C),
        ),
      );
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open browser for this resource.'),
            backgroundColor: Color(0xFFA61C1C),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error opening link: $e'),
          backgroundColor: const Color(0xFFA61C1C),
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
        backgroundColor: const Color(0xFFB8333A),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh Resources',
            icon: const Icon(Icons.refresh),
            onPressed: _loadResources,
          ),
        ],
      ),
      body: Column(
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
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF2F2),
                      border: Border.all(color: const Color(0xFF333333), width: 1.5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.school, color: Color(0xFFB8333A)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'SDG 4: Quality Education',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF7D1D22),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          'EduNest is a platform that helps students with their studies. It allows students to check their GPA, record their weekly study hours, see if they are eligible for scholarships, and find free textbooks. The main goal is to make education easier and more accessible for everyone.',
                          style: TextStyle(fontSize: 13.5, height: 1.4),
                        ),
                      ],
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
                  const SizedBox(height: 20),

                  // Section Title
                  const Text(
                    'Saved Learning Resources (Offline SQLite)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF222222),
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
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade500),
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
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFF333333), width: 1.2),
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
                                    color: const Color(0xFFEEF4FA),
                                    border: Border.all(color: const Color(0xFF2C4A6E)),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    item.category,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1E3A5F),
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
                                color: Colors.grey.shade700,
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
                                    foregroundColor: const Color(0xFF2C4A6E),
                                    side: const BorderSide(color: Color(0xFF2C4A6E)),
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
    );
  }
}
