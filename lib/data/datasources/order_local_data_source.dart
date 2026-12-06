import '../../domain/entities/order.dart';
import '../models/order_model.dart';
import 'local_database.dart';

class OrderLocalDataSource {
  static const _select = '''
    SELECT o.*, u.username AS customer_name
    FROM orders o
    JOIN users u ON u.id = o.user_id
  ''';

  final LocalDatabase localDatabase;

  OrderLocalDataSource(this.localDatabase);

  Future<int> insert(Order order) async {
    final db = await localDatabase.database;
    return db.insert('orders', OrderModel.toMap(order));
  }

  Future<Order?> getOrder(int id) async {
    final db = await localDatabase.database;
    final rows = await db.rawQuery('$_select WHERE o.id = ? LIMIT 1', [id]);
    return rows.isEmpty ? null : OrderModel.fromMap(rows.first);
  }

  Future<List<Order>> getOrdersForUser(int userId) async {
    final db = await localDatabase.database;
    final rows = await db.rawQuery(
      '$_select WHERE o.user_id = ? ORDER BY o.created_at DESC, o.id DESC',
      [userId],
    );
    return rows.map(OrderModel.fromMap).toList();
  }

  Future<List<Order>> getAllOrders({OrderStatus? status}) async {
    final db = await localDatabase.database;
    final rows = status == null
        ? await db.rawQuery('$_select ORDER BY o.created_at DESC, o.id DESC')
        : await db.rawQuery(
            '$_select WHERE o.status = ? ORDER BY o.created_at DESC, o.id DESC',
            [status.name],
          );
    return rows.map(OrderModel.fromMap).toList();
  }

  Future<void> updateStatus(int id, OrderStatus status, DateTime at) async {
    final db = await localDatabase.database;
    final ms = at.millisecondsSinceEpoch;
    await db.update(
      'orders',
      {
        'status': status.name,
        'updated_at': ms,
        'completed_at': status == OrderStatus.completed ? ms : null,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---- aggregates for the dashboard ----

  Future<Map<String, int>> countByStatus() async {
    final db = await localDatabase.database;
    final rows = await db.rawQuery(
      'SELECT status, COUNT(*) AS n FROM orders GROUP BY status',
    );
    return {for (final r in rows) r['status'] as String: r['n'] as int};
  }

  Future<int> completedRevenueCents() async {
    final db = await localDatabase.database;
    final rows = await db.rawQuery(
      "SELECT COALESCE(SUM(total_cents), 0) AS v FROM orders "
      "WHERE status = 'completed'",
    );
    return rows.first['v'] as int;
  }

  /// (completed_at ms, total_cents) for completed orders since [from].
  Future<List<({int completedAt, int totalCents})>> completedSince(
    DateTime from,
  ) async {
    final db = await localDatabase.database;
    final rows = await db.rawQuery(
      "SELECT completed_at, total_cents FROM orders "
      "WHERE status = 'completed' AND completed_at >= ?",
      [from.millisecondsSinceEpoch],
    );
    return [
      for (final r in rows)
        (
          completedAt: r['completed_at'] as int,
          totalCents: r['total_cents'] as int,
        ),
    ];
  }

  Future<List<Map<String, Object?>>> topServices(int limit) async {
    final db = await localDatabase.database;
    return db.rawQuery(
      '''
      SELECT service_id,
             service_name,
             COUNT(*) AS order_count,
             SUM(total_cents) AS revenue_cents
      FROM orders
      WHERE status = 'completed'
      GROUP BY service_id
      ORDER BY revenue_cents DESC
      LIMIT ?
      ''',
      [limit],
    );
  }

  Future<int> customerCount() async {
    final db = await localDatabase.database;
    final rows = await db.rawQuery(
      "SELECT COUNT(*) AS n FROM users WHERE role = 'customer'",
    );
    return rows.first['n'] as int;
  }

  Future<int> activeServiceCount() async {
    final db = await localDatabase.database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS n FROM services WHERE active = 1',
    );
    return rows.first['n'] as int;
  }
}
