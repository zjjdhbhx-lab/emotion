import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/emotion_entry.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'emotion_tracker.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            emotion_type TEXT NOT NULL,
            intensity INTEGER NOT NULL,
            note TEXT DEFAULT '',
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertEntry(EmotionEntry entry) async {
    final db = await database;
    return await db.insert('entries', entry.toMap());
  }

  Future<List<EmotionEntry>> getAllEntries({int? limit, int? offset}) async {
    final db = await database;
    final maps = await db.query(
      'entries',
      orderBy: 'created_at DESC',
      limit: limit,
      offset: offset,
    );
    return maps.map((map) => EmotionEntry.fromMap(map)).toList();
  }

  Future<EmotionEntry?> getTodayEntry() async {
    final db = await database;
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final maps = await db.query(
      'entries',
      where: "date(created_at) = date(?)",
      whereArgs: [todayStr],
      orderBy: 'created_at DESC',
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return EmotionEntry.fromMap(maps.first);
  }

  Future<List<EmotionEntry>> getEntriesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final startStr = start.toIso8601String();
    final endStr = end.toIso8601String();

    final maps = await db.query(
      'entries',
      where: 'created_at >= ? AND created_at <= ?',
      whereArgs: [startStr, endStr],
      orderBy: 'created_at ASC',
    );
    return maps.map((map) => EmotionEntry.fromMap(map)).toList();
  }

  Future<int> deleteEntry(int id) async {
    final db = await database;
    return await db.delete('entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<EmotionEntry>> getAllEntriesForExport() async {
    final db = await database;
    final maps = await db.query('entries', orderBy: 'created_at ASC');
    return maps.map((map) => EmotionEntry.fromMap(map)).toList();
  }
}
