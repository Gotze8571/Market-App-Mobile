import '../../core/guards.dart';
import '../entities/market_service.dart';
import '../entities/user.dart';
import '../repositories/service_repository.dart';

class GetServicesQuery {
  final ServiceRepository repository;

  GetServicesQuery(this.repository);

  /// Customers only ever see active services; admins may ask for all.
  Future<List<MarketService>> execute(
    User actor, {
    bool includeInactive = false,
  }) {
    if (includeInactive) requireAdmin(actor);
    return repository.getServices(includeInactive: includeInactive);
  }
}
