import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/admin_session.dart';
import '../widgets/edunest_logo.dart';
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

  // Red bar at the very top. Tapping anywhere on it closes the admin area.
  Widget _buildEduNestBar() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // white status bar icons
      child: Material(
        color: const Color(0xFFB8333A),
        child: InkWell(
          onTap: () => Navigator.pop(context),
          child: const SafeArea(
            bottom: false,
            child: SizedBox(
              height: 48,
              child: Row(
                children: [
                  SizedBox(width: 16),
                  Icon(Icons.arrow_back, color: Colors.white),
                  SizedBox(width: 12),
                  EduNestLogo(size: 30),
                  SizedBox(width: 10),
                  Text(
                    'Back to main page',
                    style: TextStyle(
                      color: Colors.white,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildEduNestBar(),
          Expanded(
            // The red bar already covers the status bar area, so remove that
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
