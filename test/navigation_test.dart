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

  testWidgets('Logo opens and closes the top bar, on Info only',
      (tester) async {
    await startApp(tester);
    expect(find.text('Admin Login'), findsNothing);

    await tapAndSettle(tester, find.byType(EduNestLogo));
    expect(find.text('Admin Login'), findsOneWidget);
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

    // Changing tab closes the bar, and other tabs have no logo
    await tapAndSettle(tester, find.byType(EduNestLogo));
    await tapAndSettle(tester, tab('Books'));
    expect(find.byType(EduNestLogo), findsNothing);
    await tapAndSettle(tester, tab('Calculate'));
    expect(find.byType(EduNestLogo), findsNothing);
    await tapAndSettle(tester, tab('Info'));
    expect(find.text('Admin Login'), findsNothing);
  });

  testWidgets('Admin pages hide the bottom bar and both back ways return to Info',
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
