import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/admin_session.dart';
import '../theme/app_colors.dart';

class AdminLoginScreen extends StatefulWidget {
  final AdminSession session;
  final VoidCallback onLoginSuccess;

  const AdminLoginScreen({
    super.key,
    required this.session,
    required this.onLoginSuccess,
  });

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isChecking = false;
  String? _errorMessage;

  String get _lockedMessage =>
      'Too many failed attempts. Please wait ${widget.session.lockSecondsLeft} seconds and try again.';

  @override
  void initState() {
    super.initState();
    // The lock is kept in the session, so it still applies on a reopened page
    if (widget.session.isLocked) _errorMessage = _lockedMessage;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    // Check if login is temporarily locked
    if (widget.session.isLocked) {
      setState(() => _errorMessage = _lockedMessage);
      return;
    }

    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter both username and password.';
      });
      return;
    }

    setState(() {
      _isChecking = true;
      _errorMessage = null;
    });

    try {
      final admin = await DatabaseHelper.instance.loginAdmin(username, password);
      // Count the failure even if the page was closed while checking
      if (admin == null) widget.session.recordFailedAttempt();
      if (!mounted) return;

      if (admin == null) {
        if (widget.session.isLocked) {
          setState(() {
            _isChecking = false;
            _errorMessage =
                '3 failed attempts detected. Login locked for 15 seconds.';
          });
        } else {
          final remaining = widget.session.attemptsLeft;
          setState(() {
            _isChecking = false;
            _errorMessage =
                'Invalid username or password. ($remaining attempt(s) remaining)';
          });
        }
      } else {
        widget.session.logIn(admin);
        setState(() => _isChecking = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login successful! Welcome, ${admin.fullName}.'),
            backgroundColor: AppColors.of(context).success,
          ),
        );
        widget.onLoginSuccess();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isChecking = false;
        _errorMessage = 'Login error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // the EduNest bar is the back button
        title: const Text('Admin Portal'),
        backgroundColor: AppColors.of(context).admin,
        foregroundColor: AppColors.of(context).onFilled,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.of(context).card,
              border: Border.all(color: AppColors.of(context).border, width: 1.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.admin_panel_settings,
                  size: 46,
                  color: AppColors.of(context).adminText,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Administrator Login',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage student records and SDG 4 learning resources',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: AppColors.of(context).secondaryText),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    hintText: 'Enter admin username',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.of(context).border),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  onSubmitted: (_) => _handleLogin(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Enter password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword ? 'Show Password' : 'Hide Password',
                      icon: Icon(
                        _obscurePassword ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.of(context).border),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Inline Error Box
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.of(context).errorTint,
                      border: Border.all(color: AppColors.of(context).errorText, width: 1.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: AppColors.of(context).errorText,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: AppColors.of(context).errorText,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: _isChecking ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.of(context).admin,
                      foregroundColor: AppColors.of(context).onFilled,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                        side: BorderSide(color: AppColors.of(context).border, width: 1.4),
                      ),
                    ),
                    child: Text(
                      _isChecking ? 'Verifying...' : 'Login',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Protected with SHA-256 hashing & login attempt limit',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.5, color: AppColors.of(context).secondaryText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
