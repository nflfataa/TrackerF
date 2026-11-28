import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_constants.dart';
import '../database/database_helper.dart';
import '../models/transaction_model.dart';

/// Repository untuk tabel transactions dengan JOIN kategori & perhitungan agregasi
class TransactionRepository {
  final DatabaseHelper _dbHelper;

  TransactionRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<int> insertTransaction(TransactionModel transaction) async {
    try {
      final db = await _dbHelper.database;
      return await db.insert(
        AppConstants.tableTransactions,
        transaction.toMap(),
      );
    } catch (e) {
      throw Exception('Gagal menyimpan transaksi: $e');
    }
  }

  Future<int> updateTransaction(TransactionModel transaction) async {
    try {
      if (transaction.id == null) {
        throw Exception('ID transaksi tidak boleh kosong saat update');
      }
      final db = await _dbHelper.database;
      return await db.update(
        AppConstants.tableTransactions,
        transaction.toMap(),
        where: 'id = ?',
        whereArgs: [transaction.id],
      );
    } catch (e) {
      throw Exception('Gagal memperbarui transaksi: $e');
    }
  }

  Future<int> deleteTransaction(int id) async {
    try {
      final db = await _dbHelper.database;
      return await db.delete(
        AppConstants.tableTransactions,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Gagal menghapus transaksi: $e');
    }
  }

  Future<int> deleteAllTransactions() async {
    try {
      final db = await _dbHelper.database;
      return await db.delete(AppConstants.tableTransactions);
    } catch (e) {
      throw Exception('Gagal menghapus semua transaksi: $e');
    }
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    try {
      final db = await _dbHelper.database;
      final result = await db.rawQuery('''
        SELECT 
          t.id,
          t.amount,
          t.type,
          t.category_id,
          t.date,
          t.note,
          c.name AS category_name,
          c.icon_code AS category_icon_code,
          c.color_hex AS category_color_hex
        FROM ${AppConstants.tableTransactions} t
        LEFT JOIN ${AppConstants.tableCategories} c ON t.category_id = c.id
        ORDER BY t.date DESC, t.id DESC;
      ''');

      return result.map((m) => TransactionModel.fromMap(m)).toList();
    } catch (e) {
      throw Exception('Gagal memuat daftar transaksi: $e');
    }
  }

  Future<List<TransactionModel>> getRecentTransactions({int limit = 5}) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.rawQuery('''
        SELECT 
          t.id,
          t.amount,
          t.type,
          t.category_id,
          t.date,
          t.note,
          c.name AS category_name,
          c.icon_code AS category_icon_code,
          c.color_hex AS category_color_hex
        FROM ${AppConstants.tableTransactions} t
        LEFT JOIN ${AppConstants.tableCategories} c ON t.category_id = c.id
        ORDER BY t.date DESC, t.id DESC
        LIMIT ?;
      ''', [limit]);

      return result.map((m) => TransactionModel.fromMap(m)).toList();
    } catch (e) {
      throw Exception('Gagal memuat transaksi terbaru: $e');
    }
  }

  Future<int> getTotalIncome() async {
    try {
      final db = await _dbHelper.database;
      final result = await db.rawQuery('''
        SELECT COALESCE(SUM(amount), 0) AS total 
        FROM ${AppConstants.tableTransactions} 
        WHERE type = ?;
      ''', [AppConstants.typeIncome]);
      final total = result.first['total'] as num?;
      return total?.toInt() ?? 0;
    } catch (e) {
      throw Exception('Gagal menghitung total pemasukan: $e');
    }
  }

  Future<int> getTotalExpense() async {
    try {
      final db = await _dbHelper.database;
      final result = await db.rawQuery('''
        SELECT COALESCE(SUM(amount), 0) AS total 
        FROM ${AppConstants.tableTransactions} 
        WHERE type = ?;
      ''', [AppConstants.typeExpense]);
      final total = result.first['total'] as num?;
      return total?.toInt() ?? 0;
    } catch (e) {
      throw Exception('Gagal menghitung total pengeluaran: $e');
    }
  }
}
