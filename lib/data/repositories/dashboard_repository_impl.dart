import '../../domain/entities/dashboard_stats.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/order_local_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  static const topServiceLimit = 5;

  final OrderLocalDataSource dataSource;

  DashboardRepositoryImpl(this.dataSource);

  @override
  Future<DashboardStats> getStats({
    required DateTime today,
    required int days,
  }) async {
    // Bucket by local calendar day; done in Dart so "today" matches the
    // device's time zone rather than SQLite's UTC.
    final firstDay = DateTime(today.year, today.month, today.day - (days - 1));
    final buckets = <DateTime, ({int revenue, int count})>{
      for (var i = 0; i < days; i++)
        DateTime(firstDay.year, firstDay.month, firstDay.day + i):
            (revenue: 0, count: 0),
    };
    for (final row in await dataSource.completedSince(firstDay)) {
      final t = DateTime.fromMillisecondsSinceEpoch(row.completedAt);
      final key = DateTime(t.year, t.month, t.day);
      final b = buckets[key];
      if (b != null) {
        buckets[key] = (revenue: b.revenue + row.totalCents, count: b.count + 1);
      }
    }

    final byStatusName = await dataSource.countByStatus();
    final byStatus = {
      for (final s in OrderStatus.values) s: byStatusName[s.name] ?? 0,
    };

    return DashboardStats(
      totalOrders: byStatus.values.fold(0, (a, b) => a + b),
      ordersByStatus: byStatus,
      revenueCents: await dataSource.completedRevenueCents(),
      customerCount: await dataSource.customerCount(),
      activeServiceCount: await dataSource.activeServiceCount(),
      dailySales: [
        for (final e in buckets.entries)
          DailySales(
            day: e.key,
            revenueCents: e.value.revenue,
            orderCount: e.value.count,
          ),
      ],
      topServices: [
        for (final r in await dataSource.topServices(topServiceLimit))
          ServiceSales(
            serviceId: r['service_id'] as int,
            serviceName: r['service_name'] as String,
            orderCount: r['order_count'] as int,
            revenueCents: r['revenue_cents'] as int,
          ),
      ],
    );
  }
}
