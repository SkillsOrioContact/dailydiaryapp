import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/diary_entry.dart';
import 'dart:io';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dailydiary.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';

    await db.execute('''
CREATE TABLE diary_entries (
  id $idType,
  title $textType,
  body $textType,
  date $textType,
  mood $textType,
  tags $textType
  )
''');
  }

  Future<DiaryEntry> create(DiaryEntry entry) async {
    final db = await instance.database;
    await db.insert('diary_entries', entry.toMap());
    return entry;
  }

  Future<DiaryEntry> readEntry(String id) async {
    final db = await instance.database;

    final maps = await db.query(
      'diary_entries',
      columns: ['id', 'title', 'body', 'date', 'mood', 'tags'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return DiaryEntry.fromMap(maps.first);
    } else {
      throw Exception('ID $id not found');
    }
  }

  Future<List<DiaryEntry>> readAllEntries() async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query('diary_entries', orderBy: orderBy);

    return result.map((json) => DiaryEntry.fromMap(json)).toList();
  }

  Future<int> update(DiaryEntry entry) async {
    final db = await instance.database;

    return db.update(
      'diary_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<int> delete(String id) async {
    final db = await instance.database;

    return await db.delete(
      'diary_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  void forceReopen() {
    _database = null;
  }

  Future<String> getDatabasePath() async {
      final dbPath = await getDatabasesPath();
      return join(dbPath, 'dailydiary.db');
  }
}
