import '../entities/market_service.dart';

abstract class ServiceRepository {
  Future<List<MarketService>> getServices({bool includeInactive = false});
  Future<MarketService?> getService(int id);

  /// Inserts when `service.id` is null, otherwise updates. Returns the id.
  Future<int> saveService(MarketService service);
}
