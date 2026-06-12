// lib/helpers/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/laporan.dart';

class DatabaseHelper {
  static Database? _database;
  static const String _dbName = 'laporcepat.db';
  static const int _dbVersion = 1;
  static const String _tableName = 'laporan';

  // Singleton pattern agar hanya ada satu instance database
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            judul TEXT NOT NULL,
            deskripsi TEXT NOT NULL,
            latitude REAL,
            longitude REAL,
            foto_path TEXT,
            tanggal TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // INSERT - Simpan laporan baru
  static Future<int> insertLaporan(Laporan laporan) async {
    final db = await database;
    return await db.insert(
      _tableName,
      laporan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // SELECT ALL - Ambil semua laporan, diurutkan terbaru
  static Future<List<Laporan>> getAllLaporan() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (i) => Laporan.fromMap(maps[i]));
  }

  // SELECT BY ID - Ambil satu laporan
  static Future<Laporan?> getLaporanById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Laporan.fromMap(maps.first);
  }

  // DELETE - Hapus laporan berdasarkan ID
  static Future<int> deleteLaporan(int id) async {
    final db = await database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // COUNT - Hitung total laporan
  static Future<int> countLaporan() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM $_tableName');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}