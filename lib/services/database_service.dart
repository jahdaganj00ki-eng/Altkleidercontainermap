import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/container_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'altkleider_dresden.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE containers(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            lat REAL,
            lon REAL,
            operator TEXT,
            description TEXT,
            address TEXT,
            is_free_clothing INTEGER,
            is_user_added INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE app_settings(
            key TEXT PRIMARY KEY,
            value TEXT
          )
        ''');
      },
    );
  }

  Future<void> initialLoadIfEmpty() async {
    final db = await database;
    var count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM containers'));
    if (count == 0) {
      await importInitialData();
    }
  }

  Future<void> importInitialData() async {
    final db = await database;
    final String response = await rootBundle.loadString('initial_containers.json');
    final List<dynamic> data = json.decode(response);

    Batch batch = db.batch();
    for (var item in data) {
      batch.insert('containers', ClothingContainer.fromJson(item).toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<ClothingContainer>> getContainers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('containers');
    return List.generate(maps.length, (i) => ClothingContainer.fromMap(maps[i]));
  }

  Future<void> insertContainer(ClothingContainer container) async {
    final db = await database;
    await db.insert('containers', container.toMap());
  }

  Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (maps.isNotEmpty) {
      return maps.first['value'];
    }
    return null;
  }
}
