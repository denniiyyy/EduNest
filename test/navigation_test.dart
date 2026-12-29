import 'package:edureach_app/database/database_helper.dart';
import 'package:edureach_app/models/learning_resource_model.dart';
import 'package:edureach_app/screens/admin_dashboard_screen.dart';
import 'package:edureach_app/screens/admin_login_screen.dart';
import 'package:edureach_app/screens/books_api_screen.dart';
import 'package:edureach_app/widgets/edunest_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(setUpTestDatabase);
  setUp(useSettings);
  tearDownAll(tearDownTestDatabase);

  int selectedTab(WidgetTester tester) => tester
      .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
      .currentIndex;

  testWidgets('Bottom bar shows Info, Books, Calculate in that order',
      (tester) async {
    await startApp(tester);
    final bar =
        tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
    expect(
      bar.items.map((item) => item.label).toList(),
      ['Info', 'Books', 'Calculate'],
    );
    expect(bar.currentIndex, 0);
  });

  testWidgets('Start button on Info opens Calculate', (tester) async {
    await startApp(tester);
    await tapAndSettle(tester, find.text('Start GPA & Study Calculator'));
    expect(selectedTab(tester), 2);
    expect(find.text('1. Student Details'), findsOneWidget);
  });

  testWidgets('Books is built on first visit and calculator form is kept',
      (tester) async {
    await startApp(tester);
    expect(find.byType(BooksApiScreen, skipOffstage: false), findsNothing);

    await tapAndSettle(tester, tab('Calculate'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name *'),
      'Ali Bin Ahmad',
    );
    await tapAndSettle(tester, tab('Books'));
    expect(find.byType(BooksApiScreen), findsOneWidget);
    expect(find.text('Ali Bin Ahmad'), findsNothing);

    await tapAndSettle(tester, tab('Calculate'));
    expect(find.text('Ali Bin Ahmad'), findsOneWidget);
  });

  testWidgets('Logo opens and closes the menu on all three tabs',
      (tester) async {
    await startApp(tester);
    Finder inTopBar(Finder finder) =>
        find.descendant(of: find.byType(AppBar), matching: finder);

    for (final name in ['Info', 'Books', 'Calculate']) {
      await tapAndSettle(tester, tab(name));
      expect(inTopBar(find.text('EduNest')), findsOneWidget);
      expect(
        inTopBar(find.byTooltip('Refresh Resources')),
        name == 'Info' ? findsOneWidget : findsNothing,
      );
      expect(
        inTopBar(find.text('Reset')),
        name == 'Calculate' ? findsOneWidget : findsNothing,
      );
      expect(find.text('Admin Login'), findsNothing);

      await tapAndSettle(tester, find.byType(EduNestLogo));
      expect(find.text('Admin Login'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      await tapAndSettle(tester, find.byType(EduNestLogo));
      expect(find.text('Admin Login'), findsNothing);

      final touchArea = tester.getSize(
        find.ancestor(
          of: find.byType(EduNestLogo),
          matching: find.byType(InkWell),
        ),
      );
      expect(touchArea.width, greaterThanOrEqualTo(48));
      expect(touchArea.height, greaterThanOrEqualTo(48));

      // Leave it open: changing tab closes it, here and on the next tab
      await tapAndSettle(tester, find.byType(EduNestLogo));
      await tapAndSettle(tester, tab(name == 'Info' ? 'Books' : 'Info'));
      expect(find.text('Admin Login'), findsNothing);
      await tapAndSettle(tester, tab(name));
      expect(find.text('Admin Login'), findsNothing);
    }
  });

  testWidgets('Opening the menu hides the keyboard', (tester) async {
    await startApp(tester);
    await tapAndSettle(tester, tab('Calculate'));
    await tester.showKeyboard(find.widgetWithText(TextFormField, 'Full Name *'));
    expect(tester.testTextInput.isVisible, isTrue);
    await tapAndSettle(tester, find.byType(EduNestLogo));
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('Menu, login and logout keep the form, the search and the tab',
      (tester) async {
    await startApp(tester);
    await tapAndSettle(tester, tab('Books'));
    await tester.enterText(find.byType(TextField), 'Networking');
    await tapAndSettle(tester, tab('Calculate'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name *'),
      'Half done',
    );

    // Log in from Calculate, come back, then log out from its menu
    await tapAndSettle(tester, find.byType(EduNestLogo));
    expect(find.text('Half done'), findsOneWidget);
    await tapAndSettle(tester, find.text('Admin Login'));
    await submitLogin(tester, 'admin123');
    await tapAndSettle(tester, find.text('Back to main page'));
    expect(selectedTab(tester), 2);
    expect(find.text('Half done'), findsOneWidget);

    await tapAndSettle(tester, find.byType(EduNestLogo));
    expect(find.text('Admin Dashboard'), findsOneWidget);
    await tapAndSettle(tester, find.text('Logout'));
    expect(find.text('Logged out of Admin Portal.'), findsOneWidget);
    expect(selectedTab(tester), 2);
    expect(find.text('Half done'), findsOneWidget);

    await tapAndSettle(tester, tab('Books'));
    expect(find.text('Networking'), findsOneWidget);
  });

  testWidgets('Settings and admin go back to the tab they were opened from',
      (tester) async {
    await startApp(tester);
    await tapAndSettle(tester, tab('Books'));
    await tester.enterText(find.byType(TextField), 'Networking');

    await openSettings(tester);
    await tapAndSettle(tester, find.byType(BackButton));
    expect(selectedTab(tester), 1);

    await openAdminLogin(tester);
    await tester.binding.handlePopRoute(); // Android back button
    await settle(tester);
    expect(selectedTab(tester), 1);
    expect(find.text('Networking'), findsOneWidget);
  });

  testWidgets('Student tabs do not show technical words', (tester) async {
    await startApp(tester);
    for (final name in ['Info', 'Books', 'Calculate']) {
      await tapAndSettle(tester, tab(name));
      expect(find.textContaining('SQLite'), findsNothing);
      expect(find.textContaining('Open Library API'), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
      if (name == 'Books') {
        // The test has no internet, so this is the connection error
        expect(
          find.text(
            'Unable to load books. Please check your internet connection and try again.',
          ),
          findsOneWidget,
        );
      }
    }
  });

  testWidgets('Books has room for the menu and the error on a short screen',
      (tester) async {
    tester.view.physicalSize = const Size(800, 440);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester);
    await tapAndSettle(tester, tab('Books'));
    await tapAndSettle(tester, find.byType(EduNestLogo));
    // An overflow would fail the test
    expect(find.text('Settings'), findsOneWidget);
    expect(find.textContaining('Unable to load books.'), findsOneWidget);
  });

  testWidgets('Admin pages hide the bottom bar and both back ways return to the tab',
      (tester) async {
    await startApp(tester);

    await openAdminLogin(tester);
    expect(find.byType(AdminLoginScreen), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.byType(BackButton), findsNothing);
    await tapAndSettle(tester, find.text('Back to main page'));
    expect(selectedTab(tester), 0);

    await openAdminLogin(tester);
    await tester.binding.handlePopRoute(); // Android back button
    await settle(tester);
    expect(find.byType(AdminLoginScreen), findsNothing);
    expect(selectedTab(tester), 0);
  });

  testWidgets('Admin stays logged in on Info, and logout closes the dashboard',
      (tester) async {
    await startApp(tester);
    await openAdminLogin(tester);
    await submitLogin(tester, 'admin123');
    expect(find.byType(AdminDashboardScreen), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.byType(BackButton), findsNothing);

    // A resource saved while in admin appears on Info straight away
    await tester.runAsync(
      () => DatabaseHelper.instance.insertLearningResource(
        LearningResourceModel(
          adminId: 1,
          title: 'Resource added by admin',
          author: 'Test',
          category: 'Test',
          description: 'Test',
          createdAt: '2026-01-01 10:00',
        ),
      ),
    );
    await tapAndSettle(tester, find.text('Back to main page'));
    expect(find.text('Resource added by admin'), findsOneWidget);

    // Still logged in, so the bar offers the dashboard
    await tapAndSettle(tester, find.byType(EduNestLogo));
    expect(find.text('Admin Login'), findsNothing);
    await tapAndSettle(tester, find.text('Admin Dashboard'));
    expect(find.byType(AdminDashboardScreen), findsOneWidget);

    // Logout on the dashboard shows the login page
    await tapAndSettle(tester, find.byTooltip('Logout'));
    expect(find.byType(AdminDashboardScreen), findsNothing);
    expect(find.byType(AdminLoginScreen), findsOneWidget);
    expect(find.text('Logged out of Admin Portal.'), findsOneWidget);

    // Leaving and reopening still asks for a login
    await tapAndSettle(tester, find.text('Back to main page'));
    await openAdminLogin(tester);
    expect(find.byType(AdminLoginScreen), findsOneWidget);
    expect(find.byType(AdminDashboardScreen), findsNothing);
  });

  testWidgets('Logout from the Info top bar stays on Info', (tester) async {
    await startApp(tester);
    await openAdminLogin(tester);
    await submitLogin(tester, 'admin123');
    await tapAndSettle(tester, find.text('Back to main page'));

    await tapAndSettle(tester, find.byType(EduNestLogo));
    await tapAndSettle(tester, find.text('Logout'));
    expect(selectedTab(tester), 0);
    expect(find.byType(AdminLoginScreen), findsNothing);
    expect(find.text('Logged out of Admin Portal.'), findsOneWidget);

    await tapAndSettle(tester, find.byType(EduNestLogo));
    expect(find.text('Admin Login'), findsOneWidget);
    expect(find.text('Admin Dashboard'), findsNothing);
  });

  testWidgets('Login lock is kept after leaving and reopening the page',
      (tester) async {
    await startApp(tester);
    await openAdminLogin(tester);
    for (int i = 0; i < 3; i++) {
      await submitLogin(tester, 'wrong');
    }
    expect(find.textContaining('Login locked for 15 seconds'), findsOneWidget);

    await tapAndSettle(tester, find.text('Back to main page'));
    await openAdminLogin(tester);
    expect(find.textContaining('Too many failed attempts'), findsOneWidget);

    // Even the correct password is refused while locked
    await submitLogin(tester, 'admin123');
    expect(find.byType(AdminDashboardScreen), findsNothing);
    expect(find.textContaining('Too many failed attempts'), findsOneWidget);
  });
}
