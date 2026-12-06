import '../../domain/entities/market_service.dart';
import '../models/service_model.dart';
import 'local_database.dart';

class ServiceLocalDataSource {
  final LocalDatabase localDatabase;

  ServiceLocalDataSource(this.localDatabase);

  Future<List<MarketService>> getServices({required bool includeInactive}) async {
    final db = await localDatabase.database;
    final rows = await db.query(
      'services',
      where: includeInactive ? null : 'active = 1',
      orderBy: 'name COLLATE NOCASE',
    );
    return rows.map(ServiceModel.fromMap).toList();
  }

  Future<MarketService?> getService(int id) async {
    final db = await localDatabase.database;
    final rows = await db.query(
      'services',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : ServiceModel.fromMap(rows.first);
  }

  Future<int> insert(MarketService service) async {
    final db = await localDatabase.database;
    return db.insert('services', ServiceModel.toMap(service));
  }

  Future<void> update(MarketService service) async {
    final db = await localDatabase.database;
    await db.update(
      'services',
      ServiceModel.toMap(service),
      where: 'id = ?',
      whereArgs: [service.id],
    );
  }
}
