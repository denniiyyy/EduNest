import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/admin_session.dart';
import '../theme/app_colors.dart';
import '../widgets/edunest_logo.dart';
import '../widgets/gradient_bar.dart';
import 'admin_dashboard_screen.dart';
import 'admin_login_screen.dart';

// Full-screen admin area, opened on top of the main screen.
// Shows the login page when logged out and the dashboard when logged in.
class AdminPortalScreen extends StatefulWidget {
  final AdminSession session;

  const AdminPortalScreen({super.key, required this.session});

  @override
  State<AdminPortalScreen> createState() => _AdminPortalScreenState();
}

class _AdminPortalScreenState extends State<AdminPortalScreen> {
  Widget _buildAdminPage() {
    final admin = widget.session.admin;
    if (admin == null) {
      return AdminLoginScreen(
        session: widget.session,
        onLoginSuccess: () => setState(() {}),
      );
    }
    return AdminDashboardScreen(
      admin: admin,
      onLogout: () => setState(() => widget.session.logOut()),
    );
  }

  // Green bar at the very top. Tapping anywhere on it closes the admin area.
  Widget _buildEduNestBar() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // white status bar icons
      child: GradientBar(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => Navigator.pop(context),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Icon(Icons.arrow_back, color: AppColors.of(context).onFilled),
                    const SizedBox(width: 12),
                    const EduNestLogo(size: 30),
                    const SizedBox(width: 10),
                    Text(
                      'Back to main page',
                      style: TextStyle(
                        color: AppColors.of(context).onFilled,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildEduNestBar(),
          Expanded(
            // The green bar already covers the status bar area, so remove that
            // space here or the navy AppBar would add it a second time.
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: _buildAdminPage(),
            ),
          ),
        ],
      ),
    );
  }
}
