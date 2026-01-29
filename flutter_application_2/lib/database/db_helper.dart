import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app.db');

    debugPrint("DB PATH: $path");

    final db = await openDatabase(
      path,
      version: 4,
      onCreate: (db, version) async {
        debugPrint("CREATING TABLES");

        // Users table
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT UNIQUE,
            phone TEXT,
            password TEXT
          )
        ''');

        // Transactions table
        await db.execute('''
          CREATE TABLE transactions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            amount REAL,
            type TEXT, -- income / expense
            date TEXT
          )
        ''');

        // Savings summary
        await db.execute('''
          CREATE TABLE summary(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            total REAL,
            target REAL,
            rate REAL
          )
        ''');

        // Savings goals
        await db.execute('''
          CREATE TABLE goals(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            saved REAL,
            target REAL
          )
        ''');
      },
    );

    debugPrint("DATABASE OPENED AT: $path");
    return db;
  }

  // ------------------- Users -------------------

  static Future<int> insertUser(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(
      'users',
      {
        "name": data['name'].trim(),
        "email": data['email'].trim(),
        "phone": data['phone'].trim(),
        "password": data['password'].trim(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Map<String, dynamic>?> login(
      String email, String password) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim(), password.trim()],
    );
    return res.isNotEmpty ? res.first : null;
  }

  static Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query('users');
  }

  // ------------------- Transactions -------------------

  static Future<int> insertTransaction({
    required String title,
    required double amount,
    required String type,
    required String date,
  }) async {
    final db = await database;
    return await db.insert('transactions', {
      'title': title,
      'amount': amount,
      'type': type,
      'date': date,
    });
  }

  static Future<List<Map<String, dynamic>>> getTransactions() async {
    final db = await database;
    return await db.query('transactions', orderBy: 'date DESC');
  }

  static Future<double> totalExpense() async {
    final db = await database;
    final res = await db.rawQuery(
        "SELECT SUM(amount) total FROM transactions WHERE type='expense'");
    return (res.first['total'] as num?)?.toDouble() ?? 0;
  }

  static Future<double> todayExpense() async {
    final db = await database;
    final res = await db.rawQuery("""
      SELECT SUM(amount) total FROM transactions 
      WHERE type='expense' AND date = date('now')
    """);
    return (res.first['total'] as num?)?.toDouble() ?? 0;
  }

  static Future<List<double>> last7DaysExpense() async {
    final db = await database;
    List<double> result = List.filled(7, 0);

    for (int i = 0; i < 7; i++) {
      final date = DateTime.now().subtract(Duration(days: 6 - i));
      final day = date.toIso8601String().split('T')[0];

      final res = await db.rawQuery(
        "SELECT SUM(amount) as total FROM transactions WHERE type='expense' AND date=?",
        [day],
      );

      result[i] = (res.first['total'] as num?)?.toDouble() ?? 0;
    }
    return result;
  }

  static Future<List<double>> yearlyExpense() async {
    final db = await database;
    List<double> result = List.filled(12, 0);
    final year = DateTime.now().year;

    for (int m = 1; m <= 12; m++) {
      final start = "$year-${m.toString().padLeft(2, '0')}-01";
      final end = "$year-${m.toString().padLeft(2, '0')}-31";

      final res = await db.rawQuery(
        "SELECT SUM(amount) as total FROM transactions WHERE type='expense' AND date BETWEEN ? AND ?",
        [start, end],
      );

      result[m - 1] = (res.first['total'] as num?)?.toDouble() ?? 0;
    }
    return result;
  }

  static Future<List<double>> currentWeekExpense() async {
    final db = await database;
    List<double> data = List.filled(7, 0);

    DateTime now = DateTime.now();
    DateTime sunday = now.subtract(Duration(days: now.weekday % 7));

    for (int i = 0; i < 7; i++) {
      DateTime day = sunday.add(Duration(days: i));
      String date = day.toIso8601String().split('T')[0];

      final res = await db.rawQuery(
        "SELECT SUM(amount) as total FROM transactions WHERE type='expense' AND date=?",
        [date],
      );

      data[i] = (res.first['total'] as num?)?.toDouble() ?? 0;
    }

    return data;
  }

  // ------------------- Savings (Summary + Goals) -------------------

  static Future<void> insertSummary(Map<String, dynamic> data) async {
    final db = await database;
    await db.delete('summary'); // Only one row
    await db.insert('summary', data);
  }

  static Future<Map<String, dynamic>> getSummary() async {
    final db = await database;
    final res = await db.query('summary');
    if (res.isEmpty) {
      return {'total': 0.0, 'target': 1000.0, 'rate': 0.0};
    }
    return res.first;
  }

  static Future<void> insertGoal(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('goals', data);
  }

  static Future<List<Map<String, dynamic>>> getGoals() async {
    final db = await database;
    final res = await db.query('goals');

    return res.map((g) {
      final double saved = (g['saved'] as num?)?.toDouble() ?? 0.0;
      final double target =
          (g['target'] as num?)?.toDouble() ?? 1.0; // avoid divide by 0
      double percent = (target > 0) ? (saved / target) * 100 : 0;
      if (percent > 100) percent = 100;

      return {
        'id': g['id'],
        'title': g['title'] ?? '',
        'saved': saved,
        'target': target,
        'percent': percent.toInt(),
      };
    }).toList();
  }

  static Future<void> updateGoal(int id, Map<String, dynamic> data) async {
    final db = await database;
    await db.update('goals', data, where: 'id=?', whereArgs: [id]);
  }

  static Future<void> deleteGoal(int id) async {
    final db = await database;
    await db.delete('goals', where: 'id=?', whereArgs: [id]);
  }
}
