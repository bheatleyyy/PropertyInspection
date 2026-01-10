import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:finalproject/inspection.dart';

class DatabaseHelper {
  static final _databaseName = "property_inspection.db";
  static final _databaseVersion = 1;
  static final tablename = 'tbl_inspections';

  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tablename (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            property_name TEXT,
            description TEXT,
            rating TEXT,
            latitude REAL,
            longitude REAL,
            date TEXT,
            photos TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertInspection(Inspection inspection) async {
    final db = await database;
    final data = inspection.toMap();
    data.remove("id");
    return await db.insert(tablename, data);
  }

  Future<List<Inspection>> getAllInspections() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      tablename,
      orderBy: 'id DESC',
    );
    return result.map((e) => Inspection.fromMap(e)).toList();
  }

  Future<Inspection?> getInspectionById(int id) async {
    final db = await database;
    final result = await db.query(tablename, where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) {
      return Inspection.fromMap(result.first);
    }
    return null;
  }

  Future<int> updateInspection(Inspection inspection) async {
    final db = await database;
    return await db.update(
      tablename,
      inspection.toMap(),
      where: 'id = ?',
      whereArgs: [inspection.id],
    );
  }

  Future<int> deleteInspection(int id) async {
    final db = await database;
    return await db.delete(tablename, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> closeDb() async {
    final db = await database;
    await db.close();
  }
}