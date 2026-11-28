import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_constants.dart';
import '../database/database_helper.dart';
import '../models/category_model.dart';

/// Repository untuk tabel categories dengan penanganan try/catch aman
class CategoryRepository {
  final DatabaseHelper _dbHelper;

  CategoryRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<List<CategoryModel>> getCategoriesByType(String type) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(
        AppConstants.tableCategories,
        where: 'type = ?',
        whereArgs: [type],
        orderBy: 'id ASC',
      );
      return result.map((m) => CategoryModel.fromMap(m)).toList();
    } catch (e) {
      throw Exception('Gagal memuat kategori tipe $type: $e');
    }
  }

  Future<List<CategoryModel>> getAllCategories() async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(
        AppConstants.tableCategories,
        orderBy: 'id ASC',
      );
      return result.map((m) => CategoryModel.fromMap(m)).toList();
    } catch (e) {
      throw Exception('Gagal memuat semua kategori: $e');
    }
  }

  Future<CategoryModel?> getCategoryById(int id) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(
        AppConstants.tableCategories,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (result.isNotEmpty) {
        return CategoryModel.fromMap(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Gagal memuat kategori ID $id: $e');
    }
  }

  Future<int> insertCategory(CategoryModel category) async {
    try {
      final db = await _dbHelper.database;
      return await db.insert(
        AppConstants.tableCategories,
        category.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw Exception('Gagal menambahkan kategori: $e');
    }
  }

  Future<int> deleteCategory(int id) async {
    try {
      final db = await _dbHelper.database;
      return await db.delete(
        AppConstants.tableCategories,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Gagal menghapus kategori: $e');
    }
  }
}
