import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../data/models/category_model.dart';
import '../data/repositories/category_repository.dart';

/// Provider state kategori transaksi
class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _categoryRepository;

  CategoryProvider({CategoryRepository? categoryRepository})
      : _categoryRepository = categoryRepository ?? CategoryRepository();

  List<CategoryModel> _categories = [];
  CategoryModel? _selectedCategory;
  String _activeType = AppConstants.typeExpense;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> get categories => _categories;
  CategoryModel? get selectedCategory => _selectedCategory;
  String get activeType => _activeType;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Kategori yang sudah difilter berdasarkan pencarian
  List<CategoryModel> get filteredCategories {
    if (_searchQuery.trim().isEmpty) {
      return _categories;
    }
    final q = _searchQuery.toLowerCase();
    return _categories.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(CategoryModel category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> setType(String type) async {
    if (_activeType == type && _categories.isNotEmpty) return;
    _activeType = type;
    await loadCategories(type);
  }

  Future<void> loadCategories(String type) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _categories = await _categoryRepository.getCategoriesByType(type);
      // Set default selected category jika ada
      if (_categories.isNotEmpty) {
        if (_selectedCategory == null || _selectedCategory!.type != type) {
          _selectedCategory = _categories.first;
        }
      } else {
        _selectedCategory = null;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCustomCategory(CategoryModel category) async {
    try {
      final id = await _categoryRepository.insertCategory(category);
      final newCat = category.copyWith(id: id);
      _categories.add(newCat);
      _selectedCategory = newCat;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
