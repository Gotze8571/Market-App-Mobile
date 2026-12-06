import '../entities/dashboard_stats.dart';

abstract class DashboardRepository {
  /// Stats with daily sales for the [days] calendar days ending on [today].
  Future<DashboardStats> getStats({required DateTime today, required int days});
}
