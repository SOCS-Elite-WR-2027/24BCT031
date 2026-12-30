import 'package:sqflite/sqflite.dart';

import '../models/place.dart';

class PlaceDatabase {
  PlaceDatabase._();
  static final PlaceDatabase instance = PlaceDatabase._();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final path = '${await getDatabasesPath()}/safemate.db';
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE places (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            address TEXT NOT NULL,
            category TEXT NOT NULL,
            opening_hours TEXT NOT NULL,
            latitude REAL,
            longitude REAL,
            note TEXT NOT NULL DEFAULT '',
            is_saved INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<SafePlace>> allPlaces() async {
    final db = await database;
    final rows = await db.query('places', orderBy: 'created_at DESC');
    return rows.map(SafePlace.fromMap).toList();
  }

  Future<List<SafePlace>> savedPlaces() async {
    final db = await database;
    final rows = await db.query(
      'places',
      where: 'is_saved = ?',
      whereArgs: [1],
      orderBy: 'created_at DESC',
    );
    return rows.map(SafePlace.fromMap).toList();
  }

  Future<int> insert(SafePlace place) async {
    final db = await database;
    return db.insert('places', place.toMap()..remove('id'));
  }

  Future<int> update(SafePlace place) async {
    final db = await database;
    return db.update(
      'places',
      place.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [place.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete('places', where: 'id = ?', whereArgs: [id]);
  }
}
