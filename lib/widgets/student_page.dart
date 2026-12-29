import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'edunest_logo.dart';
import 'gradient_bar.dart';
import 'pattern_background.dart';

// What the logo menu needs to know. The main screen makes it once for all tabs.
class StudentMenu {
  // Goes up by one on every tab change and every return from the admin area
  final int refreshCount;
  final bool isAdminLoggedIn;
  final VoidCallback onOpenAdmin;
  final VoidCallback onLogout;
  final VoidCallback onOpenSettings;

  const StudentMenu({
    required this.refreshCount,
    required this.isAdminLoggedIn,
    required this.onOpenAdmin,
    required this.onLogout,
    required this.onOpenSettings,
  });
}

// Info, Books and Calculate all use this page: the same top bar with the
// clickable logo, the menu under it, and the pattern behind the content.
class StudentPage extends StatefulWidget {
  final StudentMenu menu;
  final List<Widget> actions; // buttons on the right side of the top bar
  final Widget child;

  const StudentPage({
    super.key,
    required this.menu,
    this.actions = const [],
    required this.child,
  });

  @override
  State<StudentPage> createState() => _StudentPageState();
}

class _StudentPageState extends State<StudentPage> {
  bool _isMenuOpen = false;

  @override
  void didUpdateWidget(StudentPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The tab was changed, so close the menu
    if (widget.menu.refreshCount != oldWidget.menu.refreshCount) {
      _isMenuOpen = false;
    }
  }

  void _toggleMenu() {
    FocusManager.instance.primaryFocus?.unfocus(); // Hide the keyboard
    setState(() => _isMenuOpen = !_isMenuOpen);
  }

  // Close the menu first, then do what the tapped item says
  void _onMenuItemTap(VoidCallback action) {
    setState(() => _isMenuOpen = false);
    action();
  }

  Widget _buildLogoButton() {
    return Tooltip(
      message: _isMenuOpen ? 'Close menu' : 'Open menu',
      child: InkWell(
        onTap: _toggleMenu,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const EduNestLogo(),
            Icon(
              _isMenuOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 20,
              color: AppColors.of(context).onFilled,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String label, VoidCallback action) {
    return TextButton.icon(
      onPressed: () => _onMenuItemTap(action),
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.of(context).accent,
        minimumSize: const Size(48, 48),
        alignment: Alignment.centerLeft,
      ),
    );
  }

  Widget _buildMenu() {
    final menu = widget.menu;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.of(context).card,
        border: Border(
          bottom: BorderSide(color: AppColors.of(context).border, width: 1.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (menu.isAdminLoggedIn) ...[
            _buildMenuItem(
              Icons.admin_panel_settings,
              'Admin Dashboard',
              menu.onOpenAdmin,
            ),
            _buildMenuItem(Icons.logout, 'Logout', menu.onLogout),
          ] else
            _buildMenuItem(Icons.login, 'Admin Login', menu.onOpenAdmin),
          _buildMenuItem(Icons.settings, 'Settings', menu.onOpenSettings),
        ],
      ),
    );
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
        actions: widget.actions,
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
              child: _isMenuOpen ? _buildMenu() : const SizedBox.shrink(),
            ),
            // Always the second item here, so opening the menu does not
            // rebuild the page and clear what was typed
            Expanded(child: widget.child),
          ],
        ),
      ),
    );
  }
}
