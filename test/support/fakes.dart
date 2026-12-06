import 'package:market_mobile/core/password_hasher.dart';
import 'package:market_mobile/domain/entities/dashboard_stats.dart';
import 'package:market_mobile/domain/entities/market_service.dart';
import 'package:market_mobile/domain/entities/order.dart';
import 'package:market_mobile/domain/entities/user.dart';
import 'package:market_mobile/domain/repositories/auth_repository.dart';
import 'package:market_mobile/domain/repositories/dashboard_repository.dart';
import 'package:market_mobile/domain/repositories/order_repository.dart';
import 'package:market_mobile/domain/repositories/service_repository.dart';
import 'package:market_mobile/injection_container.dart' as di;

/// In-memory repositories so widget tests need no real database.

class FakeAuthRepository implements AuthRepository {
  final _hasher = PasswordHasher(iterations: 1);
  final users = <String, User>{};

  @override
  Future<User?> login(String email, String password) async {
    final u = users[email];
    if (u == null || !_hasher.verify(password, u.password)) return null;
    return u;
  }

  @override
  Future<int> signup(User user) async {
    final id = users.length + 1;
    users[user.email] = User(
      id: id,
      username: user.username,
      email: user.email,
      password: _hasher.hash(user.password),
      role: user.role,
    );
    return id;
  }

  @override
  Future<bool> userExists(String email) async => users.containsKey(email);

  @override
  Future<bool> adminExists() async => users.values.any((u) => u.isAdmin);
}

class FakeServiceRepository implements ServiceRepository {
  final services = <int, MarketService>{
    1: const MarketService(id: 1, name: 'Laundry', priceCents: 2000),
    2: const MarketService(id: 2, name: 'House Cleaning', priceCents: 5000),
  };

  @override
  Future<List<MarketService>> getServices({bool includeInactive = false}) async =>
      services.values.where((s) => includeInactive || s.active).toList();

  @override
  Future<MarketService?> getService(int id) async => services[id];

  @override
  Future<int> saveService(MarketService service) async {
    final id = service.id ?? services.length + 1;
    services[id] = MarketService(
      id: id,
      name: service.name,
      description: service.description,
      priceCents: service.priceCents,
      active: service.active,
    );
    return id;
  }
}

class FakeOrderRepository implements OrderRepository {
  final FakeAuthRepository auth;
  final orders = <int, Order>{};

  FakeOrderRepository(this.auth);

  Order _withName(Order o) {
    final name = auth.users.values.firstWhere((u) => u.id == o.userId).username;
    return _copy(o, customerName: name);
  }

  Order _copy(
    Order o, {
    int? id,
    OrderStatus? status,
    DateTime? updatedAt,
    DateTime? completedAt,
    String? customerName,
  }) {
    return Order(
      id: id ?? o.id,
      userId: o.userId,
      serviceId: o.serviceId,
      serviceName: o.serviceName,
      unitPriceCents: o.unitPriceCents,
      quantity: o.quantity,
      totalCents: o.totalCents,
      status: status ?? o.status,
      notes: o.notes,
      createdAt: o.createdAt,
      updatedAt: updatedAt ?? o.updatedAt,
      completedAt: completedAt ?? o.completedAt,
      customerName: customerName ?? o.customerName,
    );
  }

  List<Order> _sorted(Iterable<Order> list) =>
      list.map(_withName).toList()..sort((a, b) => b.id!.compareTo(a.id!));

  @override
  Future<int> createOrder(Order order) async {
    final id = orders.length + 1;
    orders[id] = _copy(order, id: id);
    return id;
  }

  @override
  Future<Order?> getOrder(int id) async =>
      orders[id] == null ? null : _withName(orders[id]!);

  @override
  Future<List<Order>> getOrdersForUser(int userId) async =>
      _sorted(orders.values.where((o) => o.userId == userId));

  @override
  Future<List<Order>> getAllOrders({OrderStatus? status}) async =>
      _sorted(orders.values.where((o) => status == null || o.status == status));

  @override
  Future<void> updateStatus(int orderId, OrderStatus status, DateTime at) async {
    orders[orderId] = _copy(
      orders[orderId]!,
      status: status,
      updatedAt: at,
      completedAt: status == OrderStatus.completed ? at : null,
    );
  }
}

/// Minimal stats computed from the fake orders (no daily breakdown logic
/// beyond "today"; the real SQL path is covered in marketplace_test).
class FakeDashboardRepository implements DashboardRepository {
  final FakeOrderRepository orders;
  final FakeAuthRepository auth;
  final FakeServiceRepository services;

  FakeDashboardRepository(this.orders, this.auth, this.services);

  @override
  Future<DashboardStats> getStats({
    required DateTime today,
    required int days,
  }) async {
    final all = orders.orders.values;
    final completed = all.where((o) => o.status == OrderStatus.completed);
    final revenue = completed.fold(0, (s, o) => s + o.totalCents);
    final first = DateTime(today.year, today.month, today.day - (days - 1));
    return DashboardStats(
      totalOrders: all.length,
      ordersByStatus: {
        for (final s in OrderStatus.values)
          s: all.where((o) => o.status == s).length,
      },
      revenueCents: revenue,
      customerCount: auth.users.values.where((u) => !u.isAdmin).length,
      activeServiceCount: services.services.values.where((s) => s.active).length,
      dailySales: [
        for (var i = 0; i < days; i++)
          DailySales(
            day: DateTime(first.year, first.month, first.day + i),
            revenueCents: i == days - 1 ? revenue : 0,
            orderCount: i == days - 1 ? completed.length : 0,
          ),
      ],
      topServices: const [],
    );
  }
}

class TestBackend {
  final auth = FakeAuthRepository();
  final services = FakeServiceRepository();
  late final orders = FakeOrderRepository(auth);
  late final dashboard = FakeDashboardRepository(orders, auth, services);
}

/// Real DI graph (blocs, cubits, use cases) with the repositories swapped
/// for in-memory fakes.
Future<TestBackend> setUpTestDi() async {
  await di.sl.reset();
  di.sl.allowReassignment = true;
  await di.init();

  final backend = TestBackend();
  di.sl.registerSingleton<AuthRepository>(backend.auth);
  di.sl.registerSingleton<ServiceRepository>(backend.services);
  di.sl.registerSingleton<OrderRepository>(backend.orders);
  di.sl.registerSingleton<DashboardRepository>(backend.dashboard);

  await backend.auth.signup(const User(
    username: 'admin',
    email: 'admin@market.local',
    password: 'admin123',
    role: UserRole.admin,
  ));
  await backend.auth.signup(const User(
    username: 'alice',
    email: 'alice@example.com',
    password: 'secret123',
  ));
  return backend;
}
