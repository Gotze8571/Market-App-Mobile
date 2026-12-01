import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';

class LocalDatabase {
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
      options: OpenDatabaseOptions(version: 1, onCreate: _createDB),
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');
  }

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

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
