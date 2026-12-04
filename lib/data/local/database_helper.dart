import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'salutna_local.db');

    return openDatabase(
      fullPath,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        avatar_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        amount REAL NOT NULL,
        description TEXT,
        type TEXT NOT NULL,
        category_id TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE session (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');

    // Seed default categories
    const defaultCategories = [
      {'id': 'cat_food', 'name': 'Makanan & Minuman'},
      {'id': 'cat_transport', 'name': 'Transportasi'},
      {'id': 'cat_shopping', 'name': 'Belanja'},
      {'id': 'cat_bills', 'name': 'Tagihan & Utilitas'},
      {'id': 'cat_entertainment', 'name': 'Hiburan'},
      {'id': 'cat_health', 'name': 'Kesehatan'},
      {'id': 'cat_salary', 'name': 'Gaji'},
      {'id': 'cat_bonus', 'name': 'Bonus & Hadiah'},
      {'id': 'cat_invest', 'name': 'Investasi'},
      {'id': 'cat_other', 'name': 'Lainnya'},
    ];

    for (final cat in defaultCategories) {
      await db.insert('categories', cat);
    }
  }
}
