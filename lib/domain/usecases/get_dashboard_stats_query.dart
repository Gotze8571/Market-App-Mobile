import '../../core/guards.dart';
import '../entities/dashboard_stats.dart';
import '../entities/user.dart';
import '../repositories/dashboard_repository.dart';

class GetDashboardStatsQuery {
  final DashboardRepository repository;
  final DateTime Function() now;

  GetDashboardStatsQuery(this.repository, {DateTime Function()? now})
      : now = now ?? DateTime.now;

  Future<DashboardStats> execute(User actor, {int days = 7}) async {
    requireAdmin(actor);
    return repository.getStats(today: now(), days: days);
  }
}
