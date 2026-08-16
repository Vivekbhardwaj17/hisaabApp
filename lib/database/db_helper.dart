import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/category_model.dart';
import '../models/expense_model.dart';
import '../models/saved_place_model.dart';
import '../models/task_model.dart';

class DBHelper {
  DBHelper._internal();
  static final DBHelper instance = DBHelper._internal();

  static const String dbName = 'hisab.db';
  static const int dbVersion = 6;

  static const String tableExpenses = 'expenses';
  static const String tableCategories = 'categories';
  static const String tableSavedPlaces = 'saved_places';
  static const String tableTasks = 'tasks';

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, dbName);
    return openDatabase(
      path,
      version: dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute('ALTER TABLE $tableExpenses ADD COLUMN lat REAL');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE $tableExpenses ADD COLUMN lng REAL');
      } catch (_) {}
    }

    if (oldVersion < 3) {
      // Older upgrades (v1 databases that predate the Saved Places feature)
      // never got this table created — recreate it defensively here.
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableSavedPlaces (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE,
          icon INTEGER NOT NULL,
          lat REAL,
          lng REAL,
          updatedAt TEXT
        )
      ''');
      final count = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM $tableSavedPlaces'),
      ) ?? 0;
      if (count == 0) {
        for (final place in defaultSavedPlaces) {
          await db.insert(tableSavedPlaces, place.toMap()..remove('id'));
        }
      }
    }

    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableTasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT,
          category TEXT NOT NULL,
          priority TEXT NOT NULL,
          startTime TEXT NOT NULL,
          durationMinutes INTEGER NOT NULL,
          recurrence TEXT NOT NULL,
          recurrenceDays TEXT,
          isDone INTEGER NOT NULL,
          createdAt TEXT NOT NULL
        )
      ''');
    }

    if (oldVersion < 5) {
      // Saved places (e.g. imported from a Maps share) can legitimately share
      // a name — "Shared Location" more than once, two different "Office"
      // addresses, etc. The original UNIQUE constraint silently rejected
      // those inserts. Rebuild the table without it, keeping existing rows.
      await db.execute('ALTER TABLE $tableSavedPlaces RENAME TO saved_places_old');
      await db.execute('''
        CREATE TABLE $tableSavedPlaces (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          icon INTEGER NOT NULL,
          lat REAL,
          lng REAL,
          updatedAt TEXT
        )
      ''');
      await db.execute('''
        INSERT INTO $tableSavedPlaces (id, name, icon, lat, lng, updatedAt)
        SELECT id, name, icon, lat, lng, updatedAt FROM saved_places_old
      ''');
      await db.execute('DROP TABLE saved_places_old');
    }

    if (oldVersion < 6) {
      try {
        await db.execute('ALTER TABLE $tableSavedPlaces ADD COLUMN sourceUrl TEXT');
      } catch (_) {}
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableCategories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        icon INTEGER NOT NULL,
        color INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableExpenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        paymentMethod TEXT NOT NULL,
        description TEXT,
        notes TEXT,
        expenseDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        lat REAL,
        lng REAL
      )
    ''');

    await db.execute('CREATE INDEX idx_expense_date ON $tableExpenses (expenseDate)');
    await db.execute('CREATE INDEX idx_expense_category ON $tableExpenses (category)');

    await db.execute('''
      CREATE TABLE $tableSavedPlaces (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon INTEGER NOT NULL,
        lat REAL,
        lng REAL,
        updatedAt TEXT,
        sourceUrl TEXT
      )
    ''');

    for (final category in defaultCategories) {
      await db.insert(tableCategories, category.toMap()..remove('id'));
    }

    for (final place in defaultSavedPlaces) {
      await db.insert(tableSavedPlaces, place.toMap()..remove('id'));
    }

    await db.execute('''
      CREATE TABLE $tableTasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        category TEXT NOT NULL,
        priority TEXT NOT NULL,
        startTime TEXT NOT NULL,
        durationMinutes INTEGER NOT NULL,
        recurrence TEXT NOT NULL,
        recurrenceDays TEXT,
        isDone INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  // ---- Expenses ----

  Future<int> insertExpense(ExpenseModel expense) async {
    final db = await database;
    return db.insert(tableExpenses, expense.toMap()..remove('id'));
  }

  Future<int> updateExpense(ExpenseModel expense) async {
    final db = await database;
    return db.update(
      tableExpenses,
      expense.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> deleteExpense(int id) async {
    final db = await database;
    return db.delete(tableExpenses, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ExpenseModel>> getAllExpenses() async {
    final db = await database;
    final rows = await db.query(tableExpenses, orderBy: 'expenseDate DESC, createdAt DESC');
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<void> replaceAllExpenses(List<ExpenseModel> expenses) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(tableExpenses);
      for (final e in expenses) {
        await txn.insert(tableExpenses, e.toMap()..remove('id'));
      }
    });
  }

  // ---- Categories ----

  Future<int> insertCategory(CategoryModel category) async {
    final db = await database;
    return db.insert(tableCategories, category.toMap()..remove('id'));
  }

  Future<int> updateCategory(CategoryModel category) async {
    final db = await database;
    return db.update(
      tableCategories,
      category.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return db.delete(tableCategories, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<CategoryModel>> getAllCategories() async {
    final db = await database;
    final rows = await db.query(tableCategories, orderBy: 'name ASC');
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<void> replaceAllCategories(List<CategoryModel> categories) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(tableCategories);
      for (final c in categories) {
        await txn.insert(tableCategories, c.toMap()..remove('id'));
      }
    });
  }

  // ---- Saved Places ----

  Future<int> insertSavedPlace(SavedPlaceModel place) async {
    final db = await database;
    return db.insert(tableSavedPlaces, place.toMap()..remove('id'));
  }

  Future<int> updateSavedPlace(SavedPlaceModel place) async {
    final db = await database;
    return db.update(
      tableSavedPlaces,
      place.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [place.id],
    );
  }

  Future<int> deleteSavedPlace(int id) async {
    final db = await database;
    return db.delete(tableSavedPlaces, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<SavedPlaceModel>> getAllSavedPlaces() async {
    final db = await database;
    final rows = await db.query(tableSavedPlaces, orderBy: 'id ASC');
    return rows.map(SavedPlaceModel.fromMap).toList();
  }

  // ---- Tasks ----

  Future<int> insertTask(TaskModel task) async {
    final db = await database;
    return db.insert(tableTasks, task.toMap()..remove('id'));
  }

  Future<int> updateTask(TaskModel task) async {
    final db = await database;
    return db.update(
      tableTasks,
      task.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return db.delete(tableTasks, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TaskModel>> getAllTasks() async {
    final db = await database;
    final rows = await db.query(tableTasks, orderBy: 'startTime ASC');
    return rows.map(TaskModel.fromMap).toList();
  }
}

final List<CategoryModel> defaultCategories = [
  CategoryModel(name: 'Food', icon: Icons.restaurant.codePoint, color: 0xFFFF7043),
  CategoryModel(name: 'Fuel', icon: Icons.local_gas_station.codePoint, color: 0xFF8D6E63),
  CategoryModel(name: 'Rent', icon: Icons.home_outlined.codePoint, color: 0xFF5C6BC0),
  CategoryModel(name: 'Bills', icon: Icons.receipt_long_outlined.codePoint, color: 0xFF26A69A),
  CategoryModel(name: 'Shopping', icon: Icons.shopping_bag_outlined.codePoint, color: 0xFFEC407A),
  CategoryModel(name: 'Entertainment', icon: Icons.movie_outlined.codePoint, color: 0xFFAB47BC),
  CategoryModel(name: 'Medical', icon: Icons.local_hospital_outlined.codePoint, color: 0xFFEF5350),
  CategoryModel(name: 'Travel', icon: Icons.flight_takeoff.codePoint, color: 0xFF42A5F5),
  CategoryModel(name: 'Investment', icon: Icons.trending_up.codePoint, color: 0xFF66BB6A),
  CategoryModel(name: 'Education', icon: Icons.school_outlined.codePoint, color: 0xFF7E57C2),
  CategoryModel(name: 'Subscription', icon: Icons.subscriptions_outlined.codePoint, color: 0xFF29B6F6),
  CategoryModel(name: 'EMI', icon: Icons.account_balance_outlined.codePoint, color: 0xFFFFA726),
  CategoryModel(name: 'Salary', icon: Icons.payments_outlined.codePoint, color: 0xFF66BB6A),
  CategoryModel(name: 'Other', icon: Icons.category_outlined.codePoint, color: 0xFF9E9E9E),
];

final List<SavedPlaceModel> defaultSavedPlaces = [
  SavedPlaceModel(name: 'Home', icon: Icons.home_outlined.codePoint),
  SavedPlaceModel(name: 'Office', icon: Icons.business_outlined.codePoint),
  SavedPlaceModel(name: 'Breakfast', icon: Icons.free_breakfast_outlined.codePoint),
  SavedPlaceModel(name: 'Lunch', icon: Icons.lunch_dining_outlined.codePoint),
  SavedPlaceModel(name: 'Dinner', icon: Icons.dinner_dining_outlined.codePoint),
  SavedPlaceModel(name: 'Tea', icon: Icons.emoji_food_beverage_outlined.codePoint),
];
