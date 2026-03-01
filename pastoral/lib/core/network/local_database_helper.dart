import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabaseHelper {
  static const _databaseName = "pastorers.db";
  static const _databaseVersion = 1;

  static const tableLivestock = 'livestock';
  static const columnId = '_id';
  static const columnName = 'name';
  static const columnType = 'type';
  static const columnHealthStatus = 'health_status';
  static const columnMaturityDate = 'maturity_date';

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(path,
        version: _databaseVersion,
        onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
          CREATE TABLE $tableLivestock (
            $columnId TEXT PRIMARY KEY,
            $columnName TEXT NOT NULL,
            $columnType TEXT NOT NULL,
            $columnHealthStatus TEXT,
            $columnMaturityDate TEXT
          )
          ''');
          // Add other tables here for products, offline caching, etc.
  }
}
