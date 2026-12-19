import 'package:flutter/material.dart';
import 'models/admin_model.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/admin_login_screen.dart';
import 'screens/books_api_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/info_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EduNestApp());
}

class EduNestApp extends StatelessWidget {
  const EduNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduNest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB8333A),
          secondary: const Color(0xFF2C4A6E),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  AdminModel? _loggedInAdmin;
  int _infoRefreshTick = 0;

  void _switchTab(int index) {
    setState(() {
      _selectedIndex = index;
      // Reload Info resources whenever returning to Tab 0 so Admin edits appear
      if (index == 0) {
        _infoRefreshTick++;
      }
    });
  }

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return InfoScreen(
          key: ValueKey(_infoRefreshTick),
          onStartCalculator: () => _switchTab(1),
        );
      case 1:
        return const CalculatorScreen();
      case 2:
        return const BooksApiScreen();
      case 3:
      default:
        if (_loggedInAdmin == null) {
          return AdminLoginScreen(
            onLoginSuccess: (admin) {
              setState(() => _loggedInAdmin = admin);
            },
          );
        }
        return AdminDashboardScreen(
          admin: _loggedInAdmin!,
          onLogout: () {
            setState(() => _loggedInAdmin = null);
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdminTab = _selectedIndex == 3;
    final Color activeColor =
        isAdminTab ? const Color(0xFF2C4A6E) : const Color(0xFFB8333A);

    return Scaffold(
      body: _buildCurrentPage(),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0xFF333333), width: 1.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _switchTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: activeColor,
          unselectedItemColor: const Color(0xFF555555),
          selectedFontSize: 12,
          unselectedFontSize: 11.5,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.school_outlined),
              activeIcon: Icon(Icons.school),
              label: 'Info',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calculate_outlined),
              activeIcon: Icon(Icons.calculate),
              label: 'Calculate',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_outlined),
              activeIcon: Icon(Icons.menu_book),
              label: 'Books API',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.admin_panel_settings_outlined),
              activeIcon: Icon(Icons.admin_panel_settings),
              label: 'Admin',
            ),
          ],
        ),
      ),
    );
  }
}
