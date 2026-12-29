import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

// Internet that never answers until the test says so
class _SlowInternet extends HttpOverrides {
  final Completer<void> answer = Completer<void>();

  @override
  HttpClient createHttpClient(SecurityContext? context) => _SlowClient(answer);
}

class _SlowClient extends Fake implements HttpClient {
  final Completer<void> answer;
  _SlowClient(this.answer);

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    await answer.future;
    throw const SocketException('offline');
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUpAll(() async {
    await setUpTestDatabase();
    await clearStudents();
    await addRecord();
  });
  tearDownAll(tearDownTestDatabase);

  testWidgets('Import dialog can be closed while it is searching',
      (tester) async {
    final internet = _SlowInternet();
    await openDashboard(tester);
    await tapAndSettle(tester, find.text('Resources'));
    await tapAndSettle(tester, find.text('Import API Book'));
    await HttpOverrides.runZoned(
      () async {
        await tester.tap(find.text('Go'));
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.tap(find.text('Close'));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(AlertDialog), findsNothing);
        internet.answer.complete();
        await settle(tester);
      },
      createHttpClient: internet.createHttpClient,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Saved semesters dialog can be closed while it is loading',
      (tester) async {
    useTallScreen(tester);
    await startApp(tester);
    await tapAndSettle(tester, tab('Calculate'));
    await tapAndSettle(tester, find.text('View My Saved Semesters & CGPA'));
    await tester.enterText(find.byType(TextField).last, '52213124001');
    await tester.tap(find.text('Check'));
    // Close without giving the database time to answer
    await tester.tap(find.text('Close'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
