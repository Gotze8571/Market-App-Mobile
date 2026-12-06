import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';

class LocalDatabase {
  static const schemaVersion = 2;

  /// Database file name, or [inMemoryDatabasePath] for tests.
  final String name;

  /// Overridable so tests can use sqflite_common_ffi on the desktop.
  final DatabaseFactory? factory;

  Database? _database;

  LocalDatabase({this.name = 'market.db', this.factory});

  Future<Database> get database async {
    return _database ??= await _initDB();
  }

  Future<Database> _initDB() async {
    final dbFactory = factory ?? databaseFactory;
    final path = name == inMemoryDatabasePath
        ? name
        : join(await dbFactory.getDatabasesPath(), name);

    return dbFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'customer'
      )
    ''');
    await _createMarketplaceTables(db);
  }

  /// v1 -> v2: roles, services and orders. Existing users become customers.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'customer'",
      );
      await _createMarketplaceTables(db);
    }
  }

  Future<void> _createMarketplaceTables(Database db) async {
    await db.execute('''
      CREATE TABLE services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        price_cents INTEGER NOT NULL CHECK (price_cents > 0),
        active INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL REFERENCES users(id),
        service_id INTEGER NOT NULL REFERENCES services(id),
        service_name TEXT NOT NULL,
        unit_price_cents INTEGER NOT NULL,
        quantity INTEGER NOT NULL CHECK (quantity > 0),
        total_cents INTEGER NOT NULL,
        status TEXT NOT NULL,
        notes TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        completed_at INTEGER
      )
    ''');
    await db.execute('CREATE INDEX idx_orders_user ON orders(user_id)');
    await db.execute('CREATE INDEX idx_orders_status ON orders(status)');
    await db.execute(
      'CREATE INDEX idx_orders_completed ON orders(completed_at)',
    );

    // Starter catalogue so customers have something to order.
    const starter = [
      ['House Cleaning', 'Full clean of a home, up to 3 rooms', 5000],
      ['Laundry', 'Wash, dry and fold, per bag', 2000],
      ['Plumbing Repair', 'Call-out and first hour of work', 7500],
      ['Grocery Delivery', 'Same-day delivery from local shops', 1500],
    ];
    final batch = db.batch();
    for (final s in starter) {
      batch.insert('services', {
        'name': s[0],
        'description': s[1],
        'price_cents': s[2],
        'active': 1,
      });
    }
    await batch.commit(noResult: true);
  }

  // ---- users ----

  Future<int> createUser(UserModel user) async {
    final db = await database;
    return db.insert('users', user.toMap()..remove('id'));
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return maps.isEmpty ? null : UserModel.fromMap(maps.first);
  }

  Future<bool> userExists(String email) async {
    return await getUserByEmail(email) != null;
  }

  Future<bool> adminExists() async {
    final db = await database;
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: 'role = ?',
      whereArgs: ['admin'],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
