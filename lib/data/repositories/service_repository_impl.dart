import '../../domain/entities/market_service.dart';
import '../../domain/repositories/service_repository.dart';
import '../datasources/service_local_data_source.dart';

class ServiceRepositoryImpl implements ServiceRepository {
  final ServiceLocalDataSource dataSource;

  ServiceRepositoryImpl(this.dataSource);

  @override
  Future<List<MarketService>> getServices({bool includeInactive = false}) =>
      dataSource.getServices(includeInactive: includeInactive);

  @override
  Future<MarketService?> getService(int id) => dataSource.getService(id);

  @override
  Future<int> saveService(MarketService service) async {
    if (service.id == null) return dataSource.insert(service);
    await dataSource.update(service);
    return service.id!;
  }
}
