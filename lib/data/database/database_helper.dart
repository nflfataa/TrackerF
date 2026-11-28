import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/default_categories.dart';

/// Helper SQLite lokal untuk TrackerF
/// Sesuai aturan non-negotiable: offline-total, PRAGMA foreign_keys = ON, skema versi 1
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(AppConstants.dbName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onConfigure: _onConfigure,
      onCreate: _createDB,
    );
  }

  /// Aktifkan foreign key enforcement
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON;');
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Buat Tabel Categories
    await db.execute('''
      CREATE TABLE ${AppConstants.tableCategories} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        type TEXT NOT NULL,
        color_hex INTEGER NOT NULL DEFAULT 4287269858
      );
    ''');

    // 2. Buat Tabel Transactions
    await db.execute('''
      CREATE TABLE ${AppConstants.tableTransactions} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount INTEGER NOT NULL,
        type TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (category_id) REFERENCES ${AppConstants.tableCategories} (id) ON DELETE RESTRICT
      );
    ''');

    // 3. Seed Default Categories
    final batch = db.batch();

    for (final category in DefaultCategories.defaultExpenseCategories) {
      batch.insert(AppConstants.tableCategories, category.toMap());
    }

    for (final category in DefaultCategories.defaultIncomeCategories) {
      batch.insert(AppConstants.tableCategories, category.toMap());
    }

    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
