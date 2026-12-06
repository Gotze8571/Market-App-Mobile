import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:market_mobile/core/auth_exception.dart';
import 'package:market_mobile/core/password_hasher.dart';
import 'package:market_mobile/data/datasources/local_database.dart';
import 'package:market_mobile/data/datasources/order_local_data_source.dart';
import 'package:market_mobile/data/datasources/service_local_data_source.dart';
import 'package:market_mobile/data/repositories/auth_repository_impl.dart';
import 'package:market_mobile/data/repositories/dashboard_repository_impl.dart';
import 'package:market_mobile/data/repositories/order_repository_impl.dart';
import 'package:market_mobile/data/repositories/service_repository_impl.dart';
import 'package:market_mobile/domain/entities/market_service.dart';
import 'package:market_mobile/domain/entities/order.dart';
import 'package:market_mobile/domain/entities/user.dart';
import 'package:market_mobile/domain/usecases/cancel_order_command.dart';
import 'package:market_mobile/domain/usecases/create_order_command.dart';
import 'package:market_mobile/domain/usecases/get_all_orders_query.dart';
import 'package:market_mobile/domain/usecases/get_dashboard_stats_query.dart';
import 'package:market_mobile/domain/usecases/get_my_orders_query.dart';
import 'package:market_mobile/domain/usecases/get_services_query.dart';
import 'package:market_mobile/domain/usecases/login_query.dart';
import 'package:market_mobile/domain/usecases/save_service_command.dart';
import 'package:market_mobile/domain/usecases/seed_admin_command.dart';
import 'package:market_mobile/domain/usecases/signup_command.dart';
import 'package:market_mobile/domain/usecases/update_order_status_command.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late LocalDatabase db;
  late AuthRepositoryImpl auth;
  late ServiceRepositoryImpl services;
  late OrderRepositoryImpl orders;
  late DashboardRepositoryImpl dashboard;

  // A controllable clock so dates in stats are deterministic.
  var clock = DateTime(2026, 12, 1, 15);
  DateTime now() => clock;

  late User admin;
  late User alice;
  late User bob;

  Future<User> login(String email, String password) =>
      LoginQuery(auth).execute(email, password);

  CreateOrderCommand create() => CreateOrderCommand(orders, services, now: now);
  UpdateOrderStatusCommand update() => UpdateOrderStatusCommand(orders, now: now);

  setUp(() async {
    clock = DateTime(2026, 12, 1, 15);
    db = LocalDatabase(name: inMemoryDatabasePath, factory: databaseFactoryFfi);
    auth = AuthRepositoryImpl(db, PasswordHasher(iterations: 1));
    services = ServiceRepositoryImpl(ServiceLocalDataSource(db));
    final orderSource = OrderLocalDataSource(db);
    orders = OrderRepositoryImpl(orderSource);
    dashboard = DashboardRepositoryImpl(orderSource);

    await SeedAdminCommand(auth).execute(
      username: 'admin',
      email: 'admin@market.local',
      password: 'admin123',
    );
    await SignupCommand(auth).execute(const User(
        username: 'alice', email: 'alice@example.com', password: 'secret123'));
    await SignupCommand(auth).execute(const User(
        username: 'bob', email: 'bob@example.com', password: 'secret123'));

    admin = await login('admin@market.local', 'admin123');
    alice = await login('alice@example.com', 'secret123');
    bob = await login('bob@example.com', 'secret123');
  });

  tearDown(() => db.close());

  Future<MarketService> serviceNamed(String name) async =>
      (await services.getServices()).firstWhere((s) => s.name == name);

  group('roles', () {
    test('seeded admin logs in as admin; sign-ups are customers', () {
      expect(admin.isAdmin, isTrue);
      expect(alice.role, UserRole.customer);
    });

    test('seeding twice does not create a second admin', () async {
      final created = await SeedAdminCommand(auth).execute(
        username: 'admin2',
        email: 'admin2@market.local',
        password: 'whatever1',
      );
      expect(created, isFalse);
      expect(await auth.userExists('admin2@market.local'), isFalse);
    });

    test('customers are blocked from every admin use case', () async {
      final perm = throwsA(isA<PermissionException>());
      expect(() => GetAllOrdersQuery(orders).execute(alice), perm);
      expect(() => update().execute(alice, 1, OrderStatus.completed), perm);
      expect(
        () => SaveServiceCommand(services)
            .execute(alice, const MarketService(name: 'X', priceCents: 100)),
        perm,
      );
      expect(
        () => GetDashboardStatsQuery(dashboard, now: now).execute(alice),
        perm,
      );
      expect(
        () => GetServicesQuery(services).execute(alice, includeInactive: true),
        perm,
      );
    });
  });

  group('services', () {
    test('starter catalogue is seeded', () async {
      final list = await GetServicesQuery(services).execute(alice);
      expect(list.map((s) => s.name), contains('House Cleaning'));
      expect(list, hasLength(4));
    });

    test('admin can add, edit and hide a service', () async {
      final save = SaveServiceCommand(services);
      final id = await save.execute(
        admin,
        const MarketService(name: '  Dog Walking ', priceCents: 1200),
      );
      var s = (await services.getService(id))!;
      expect(s.name, 'Dog Walking');

      await save.execute(admin, s.copyWith(priceCents: 1500, active: false));
      s = (await services.getService(id))!;
      expect(s.priceCents, 1500);

      final visible = await GetServicesQuery(services).execute(alice);
      expect(visible.any((v) => v.id == id), isFalse);
      final all = await GetServicesQuery(services)
          .execute(admin, includeInactive: true);
      expect(all.any((v) => v.id == id), isTrue);
    });

    test('rejects empty name and non-positive price', () async {
      final save = SaveServiceCommand(services);
      expect(
        () => save.execute(admin, const MarketService(name: ' ', priceCents: 100)),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => save.execute(admin, const MarketService(name: 'A', priceCents: 0)),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('orders', () {
    test('customer creates an order priced from the stored service', () async {
      final laundry = await serviceNamed('Laundry'); // $20.00
      final id = await create().execute(
        alice,
        serviceId: laundry.id!,
        quantity: 3,
        notes: '  back door  ',
      );
      final order = (await orders.getOrder(id))!;
      expect(order.totalCents, 6000);
      expect(order.unitPriceCents, 2000);
      expect(order.status, OrderStatus.pending);
      expect(order.notes, 'back door');
      expect(order.customerName, 'alice');
    });

    test('order keeps its price after the service price changes', () async {
      final laundry = await serviceNamed('Laundry');
      final id = await create()
          .execute(alice, serviceId: laundry.id!, quantity: 1);
      await SaveServiceCommand(services)
          .execute(admin, laundry.copyWith(priceCents: 9900));
      expect((await orders.getOrder(id))!.totalCents, 2000);
    });

    test('rejects bad quantity and unavailable services', () async {
      final laundry = await serviceNamed('Laundry');
      expect(
        () => create().execute(alice, serviceId: laundry.id!, quantity: 0),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => create().execute(alice, serviceId: laundry.id!, quantity: 101),
        throwsA(isA<ValidationException>()),
      );
      await SaveServiceCommand(services)
          .execute(admin, laundry.copyWith(active: false));
      expect(
        () => create().execute(alice, serviceId: laundry.id!, quantity: 1),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => create().execute(alice, serviceId: 9999, quantity: 1),
        throwsA(isA<ValidationException>()),
      );
    });

    test('customers only see their own orders', () async {
      final s = await serviceNamed('Laundry');
      await create().execute(alice, serviceId: s.id!, quantity: 1);
      await create().execute(bob, serviceId: s.id!, quantity: 2);

      final mine = await GetMyOrdersQuery(orders).execute(alice);
      expect(mine, hasLength(1));
      expect(mine.single.userId, alice.id);

      final all = await GetAllOrdersQuery(orders).execute(admin);
      expect(all, hasLength(2));
    });

    test('customer can cancel only their own pending order', () async {
      final s = await serviceNamed('Laundry');
      final a = await create().execute(alice, serviceId: s.id!, quantity: 1);
      final cancel = CancelOrderCommand(orders, now: now);

      expect(() => cancel.execute(bob, a), throwsA(isA<NotFoundException>()));

      await update().execute(admin, a, OrderStatus.processing);
      expect(
        () => cancel.execute(alice, a),
        throwsA(isA<ValidationException>()),
      );

      final b = await create().execute(alice, serviceId: s.id!, quantity: 1);
      await cancel.execute(alice, b);
      expect((await orders.getOrder(b))!.status, OrderStatus.cancelled);
    });

    test('admin follows the status lifecycle', () async {
      final s = await serviceNamed('Laundry');
      final id = await create().execute(alice, serviceId: s.id!, quantity: 1);

      expect(
        () => update().execute(admin, id, OrderStatus.completed),
        throwsA(isA<ValidationException>()),
        reason: 'must be processed before completing',
      );
      await update().execute(admin, id, OrderStatus.processing);
      await update().execute(admin, id, OrderStatus.completed);

      final done = (await orders.getOrder(id))!;
      expect(done.status, OrderStatus.completed);
      expect(done.completedAt, clock);
      expect(
        () => update().execute(admin, id, OrderStatus.cancelled),
        throwsA(isA<ValidationException>()),
        reason: 'completed is final',
      );
    });

    test('admin can filter orders by status', () async {
      final s = await serviceNamed('Laundry');
      final a = await create().execute(alice, serviceId: s.id!, quantity: 1);
      await create().execute(bob, serviceId: s.id!, quantity: 1);
      await update().execute(admin, a, OrderStatus.processing);

      final processing = await GetAllOrdersQuery(orders)
          .execute(admin, status: OrderStatus.processing);
      expect(processing.map((o) => o.id), [a]);
    });
  });

  group('dashboard', () {
    Future<int> completeOrder(User who, String service, int qty, DateTime at) async {
      final s = await serviceNamed(service);
      clock = at;
      final id = await create().execute(who, serviceId: s.id!, quantity: qty);
      await update().execute(admin, id, OrderStatus.processing);
      await update().execute(admin, id, OrderStatus.completed);
      return id;
    }

    test('sales count completed orders only, bucketed by day', () async {
      // Today (Dec 1): 2 x Laundry = $40, 1 x Cleaning = $50
      await completeOrder(alice, 'Laundry', 2, DateTime(2026, 12, 1, 9));
      await completeOrder(bob, 'House Cleaning', 1, DateTime(2026, 12, 1, 11));
      // Nov 29: 1 x Plumbing = $75
      await completeOrder(alice, 'Plumbing Repair', 1, DateTime(2026, 11, 29, 10));
      // Nov 10: outside the 7-day window, still in all-time revenue
      await completeOrder(bob, 'Laundry', 1, DateTime(2026, 11, 10, 10));

      // Not sales: one pending, one cancelled.
      clock = DateTime(2026, 12, 1, 12);
      final laundry = await serviceNamed('Laundry');
      await create().execute(alice, serviceId: laundry.id!, quantity: 5);
      final c = await create().execute(bob, serviceId: laundry.id!, quantity: 5);
      await update().execute(admin, c, OrderStatus.cancelled);

      clock = DateTime(2026, 12, 1, 15);
      final stats =
          await GetDashboardStatsQuery(dashboard, now: now).execute(admin);

      expect(stats.totalOrders, 6);
      expect(stats.countOf(OrderStatus.completed), 4);
      expect(stats.countOf(OrderStatus.pending), 1);
      expect(stats.countOf(OrderStatus.cancelled), 1);
      expect(stats.revenueCents, 4000 + 5000 + 7500 + 2000);
      expect(stats.averageOrderCents, 18500 ~/ 4);
      expect(stats.customerCount, 2);
      expect(stats.activeServiceCount, 4);

      expect(stats.dailySales, hasLength(7));
      expect(stats.dailySales.first.day, DateTime(2026, 11, 25));
      expect(stats.dailySales.last.day, DateTime(2026, 12, 1));
      expect(stats.dailySales.last.revenueCents, 9000);
      expect(stats.dailySales.last.orderCount, 2);
      final nov29 =
          stats.dailySales.firstWhere((d) => d.day == DateTime(2026, 11, 29));
      expect(nov29.revenueCents, 7500);
      expect(stats.periodRevenueCents, 16500);

      expect(stats.topServices.first.serviceName, 'Plumbing Repair');
      final laundryRow =
          stats.topServices.firstWhere((s) => s.serviceName == 'Laundry');
      expect(laundryRow.orderCount, 2);
      expect(laundryRow.revenueCents, 6000);
    });

    test('empty marketplace gives zeroed stats', () async {
      final stats =
          await GetDashboardStatsQuery(dashboard, now: now).execute(admin);
      expect(stats.totalOrders, 0);
      expect(stats.revenueCents, 0);
      expect(stats.averageOrderCents, 0);
      expect(stats.dailySales.every((d) => d.revenueCents == 0), isTrue);
      expect(stats.topServices, isEmpty);
    });
  });

  test('upgrades a v1 database without losing users', () async {
    final dir = Directory.systemTemp.createTempSync('market_migration');
    final path = p.join(dir.path, 'v1.db');
    try {
      final hasher = PasswordHasher(iterations: 1);
      final v1 = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (d, _) => d.execute('''
            CREATE TABLE users (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              username TEXT NOT NULL,
              email TEXT NOT NULL UNIQUE,
              password TEXT NOT NULL
            )'''),
        ),
      );
      await v1.insert('users', {
        'username': 'old',
        'email': 'old@example.com',
        'password': hasher.hash('secret123'),
      });
      await v1.close();

      final upgraded = LocalDatabase(name: path, factory: databaseFactoryFfi);
      final repo = AuthRepositoryImpl(upgraded, hasher);
      final user = await LoginQuery(repo).execute('old@example.com', 'secret123');
      expect(user.role, UserRole.customer);

      final svc = ServiceRepositoryImpl(ServiceLocalDataSource(upgraded));
      expect(await svc.getServices(), hasLength(4));
      await upgraded.close();
    } finally {
      dir.deleteSync(recursive: true);
    }
  });
}
