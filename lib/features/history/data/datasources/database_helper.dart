import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/history_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'aquascan_history_v2.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            label TEXT,
            confidence REAL,
            timestamp TEXT,
            imagePath TEXT,
            probabilities TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertHistory(HistoryModel history) async {
    final db = await database;
    return await db.insert('history', history.toMap());
  }

  Future<List<HistoryModel>> getHistory() async {
    final db = await database;
    final maps = await db.query('history', orderBy: 'id DESC');
    return maps.map((map) => HistoryModel.fromMap(map)).toList();
  }

  Future<int> deleteHistory(int id) async {
    final db = await database;
    return await db.delete('history', where: 'id = ?', whereArgs: [id]);
  }
}