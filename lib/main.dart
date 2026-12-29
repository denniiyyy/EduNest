import 'package:flutter/material.dart';
import 'models/admin_session.dart';
import 'models/app_settings.dart';
import 'screens/admin_portal_screen.dart';
import 'screens/books_api_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/info_screen.dart';
import 'screens/settings_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'widgets/student_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.load();
  runApp(const EduNestApp());
}

class EduNestApp extends StatelessWidget {
  const EduNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        title: 'EduNest',
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        themeMode: settings.themeMode,
        // Normal keeps the phone's own text size. Large is 15% bigger than that.
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final phoneScale = media.textScaler.scale(14) / 14;
          return MediaQuery(
            data: settings.largeText
                ? media.copyWith(textScaler: TextScaler.linear(phoneScale * 1.15))
                : media,
            child: child!,
          );
        },
        home: const MainNavigationScreen(),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  // Bottom navigation positions, left to right
  static const int _infoTab = 0;
  static const int _booksTab = 1;
  static const int _calculateTab = 2;

  final AdminSession _adminSession = AdminSession();
  int _selectedIndex = _infoTab;
  bool _booksOpened = false;
  int _refreshCount = 0;

  void _switchTab(int index) {
    // Hide the keyboard, because the old tab stays alive behind the new one
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _selectedIndex = index;
      if (index == _booksTab) _booksOpened = true;
      _refreshCount++;
    });
  }

  Future<void> _openAdminPortal() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminPortalScreen(session: _adminSession),
      ),
    );
    if (!mounted) return;
    // Back from admin: reload Info so resource changes appear
    setState(() => _refreshCount++);
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  void _logoutAdmin() {
    setState(() => _adminSession.logOut());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logged out of Admin Portal.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The same menu under the logo on all three tabs
    final menu = StudentMenu(
      refreshCount: _refreshCount,
      isAdminLoggedIn: _adminSession.isLoggedIn,
      onOpenAdmin: _openAdminPortal,
      onLogout: _logoutAdmin,
      onOpenSettings: _openSettings,
    );
    return Scaffold(
      // IndexedStack keeps every tab alive, so a half-filled form is not lost
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          InfoScreen(
            menu: menu,
            onStartCalculator: () => _switchTab(_calculateTab),
          ),
          // Built on first visit only, so the API is not called at app launch
          _booksOpened ? BooksApiScreen(menu: menu) : const SizedBox.shrink(),
          CalculatorScreen(menu: menu),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.of(context).border, width: 1.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _switchTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.of(context).card,
          selectedItemColor: AppColors.of(context).accent,
          unselectedItemColor: AppColors.of(context).secondaryText,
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
              icon: Icon(Icons.menu_book_outlined),
              activeIcon: Icon(Icons.menu_book),
              label: 'Books',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calculate_outlined),
              activeIcon: Icon(Icons.calculate),
              label: 'Calculate',
            ),
          ],
        ),
      ),
    );
  }
}
