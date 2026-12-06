import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:market_mobile/domain/entities/order.dart';
import 'package:market_mobile/domain/entities/user.dart';
import 'package:market_mobile/presentation/pages/admin/admin_dashboard_page.dart';
import 'package:market_mobile/presentation/pages/customer/customer_home_page.dart';

import 'support/fakes.dart';

void main() {
  late TestBackend backend;
  late User alice;
  late User admin;

  setUp(() async {
    backend = await setUpTestDi();
    alice = (await backend.auth.login('alice@example.com', 'secret123'))!;
    admin = (await backend.auth.login('admin@market.local', 'admin123'))!;
  });

  Future<void> placeOrder(User who, {int serviceId = 1, int qty = 1}) {
    final s = backend.services.services[serviceId]!;
    final now = DateTime.now();
    return backend.orders.createOrder(Order(
      userId: who.id!,
      serviceId: s.id!,
      serviceName: s.name,
      unitPriceCents: s.priceCents,
      quantity: qty,
      totalCents: s.priceCents * qty,
      status: OrderStatus.pending,
      createdAt: now,
      updatedAt: now,
    ));
  }

  Finder navItem(String label) => find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      );

  group('customer', () {
    testWidgets('places an order through the form', (tester) async {
      await tester.pumpWidget(MaterialApp(home: CustomerHomePage(user: alice)));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('new_order_button')));
      await tester.pumpAndSettle();

      // House Cleaning ($50) x 2 = $100
      await tester.tap(find.byKey(const Key('service_2')));
      await tester.tap(find.byKey(const Key('qty_plus')));
      await tester.pump();
      expect(find.text('\$100.00'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('order_notes')), 'Gate code 42');
      await tester.tap(find.byKey(const Key('place_order_button')));
      await tester.pumpAndSettle();

      expect(find.text('My orders'), findsOneWidget);
      expect(find.text('House Cleaning × 2'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Order placed'), findsOneWidget);

      final saved = backend.orders.orders.values.single;
      expect(saved.userId, alice.id);
      expect(saved.totalCents, 10000);
      expect(saved.notes, 'Gate code 42');
    });

    testWidgets('cancels a pending order after confirming', (tester) async {
      await placeOrder(alice);
      await tester.pumpWidget(MaterialApp(home: CustomerHomePage(user: alice)));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Cancel order'));
      await tester.pumpAndSettle();

      expect(find.text('Cancelled'), findsOneWidget);
      expect(backend.orders.orders[1]!.status, OrderStatus.cancelled);
    });
  });

  group('admin', () {
    testWidgets('overview shows KPIs from the data', (tester) async {
      await placeOrder(alice, serviceId: 2, qty: 3); // $150
      await backend.orders
          .updateStatus(1, OrderStatus.completed, DateTime.now());
      await placeOrder(alice); // pending

      await tester.pumpWidget(MaterialApp(home: AdminDashboardPage(user: admin)));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('kpi_revenue')),
          matching: find.text('\$150.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('kpi_orders')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      expect(find.text('Sales, last 7 days'), findsOneWidget);
    });

    testWidgets('moves an order from pending to completed', (tester) async {
      await placeOrder(alice);
      await tester.pumpWidget(MaterialApp(home: AdminDashboardPage(user: admin)));
      await tester.pumpAndSettle();

      await tester.tap(navItem('Orders'));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard · Orders'), findsOneWidget);
      expect(find.textContaining('alice'), findsOneWidget);

      await tester.tap(find.byKey(const Key('order_1_processing')));
      await tester.pumpAndSettle();
      expect(backend.orders.orders[1]!.status, OrderStatus.processing);

      await tester.tap(find.byKey(const Key('order_1_completed')));
      await tester.pumpAndSettle();
      expect(backend.orders.orders[1]!.status, OrderStatus.completed);
      expect(find.byKey(const Key('order_1_cancelled')), findsNothing);
    });

    testWidgets('adds a service', (tester) async {
      await tester.pumpWidget(MaterialApp(home: AdminDashboardPage(user: admin)));
      await tester.pumpAndSettle();

      await tester.tap(navItem('Services'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add_service_button')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('service_name')), 'Dog Walking');
      await tester.enterText(find.byKey(const Key('service_price')), '12.50');
      await tester.tap(find.byKey(const Key('save_service_button')));
      await tester.pumpAndSettle();

      expect(find.text('Dog Walking'), findsOneWidget);
      final added = backend.services.services.values
          .firstWhere((s) => s.name == 'Dog Walking');
      expect(added.priceCents, 1250);
    });

    testWidgets('shows a form error for an invalid price', (tester) async {
      await tester.pumpWidget(MaterialApp(home: AdminDashboardPage(user: admin)));
      await tester.pumpAndSettle();
      await tester.tap(navItem('Services'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add_service_button')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('service_name')), 'X');
      await tester.enterText(find.byKey(const Key('service_price')), 'abc');
      await tester.tap(find.byKey(const Key('save_service_button')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a price like 25 or 25.50'), findsOneWidget);
    });
  });
}
