import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:market_mobile/presentation/pages/login_page.dart';

import 'support/fakes.dart';

void main() {
  setUp(setUpTestDi);

  Future<void> login(WidgetTester tester, String email, String password) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.enterText(find.byKey(const Key('login_email')), email);
    await tester.enterText(find.byKey(const Key('login_password')), password);
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();
  }

  testWidgets('customer login opens My orders', (tester) async {
    await login(tester, 'alice@example.com', 'secret123');
    expect(find.text('My orders'), findsOneWidget);
    expect(find.text('No orders yet'), findsOneWidget);
    expect(find.textContaining('Dashboard'), findsNothing);
  });

  testWidgets('admin login opens the dashboard', (tester) async {
    await login(tester, 'admin@market.local', 'admin123');
    expect(find.text('Dashboard · Overview'), findsOneWidget);
    expect(find.byKey(const Key('kpi_revenue')), findsOneWidget);
  });

  testWidgets('wrong password shows one clean error', (tester) async {
    await login(tester, 'alice@example.com', 'wrong');
    expect(find.text('Invalid email or password'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });

  testWidgets('logout returns to the login page', (tester) async {
    await login(tester, 'alice@example.com', 'secret123');
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });
}
