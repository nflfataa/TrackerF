import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../data/models/transaction_model.dart';
import '../data/repositories/transaction_repository.dart';

/// Provider state transaksi & perhitungan saldo realtime
/// Sesuai aturan wajib:
/// - Saldo selalu dihitung dari data transaksi
/// - Memanggil notifyListeners() saat tambah, ubah, atau hapus transaksi
class TransactionProvider extends ChangeNotifier {
  final TransactionRepository _repository;

  TransactionProvider({TransactionRepository? repository})
      : _repository = repository ?? TransactionRepository();

  List<TransactionModel> _transactions = [];
  List<TransactionModel> _recentTransactions = [];
  int _totalIncome = 0;
  int _totalExpense = 0;
  bool _isLoading = false;
  String? _errorMessage;

  List<TransactionModel> get transactions => _transactions;
  List<TransactionModel> get recentTransactions => _recentTransactions;
  int get totalIncome => _totalIncome;
  int get totalExpense => _totalExpense;

  /// Saldo selalu dihitung dari totalIncome - totalExpense
  int get balance => _totalIncome - _totalExpense;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transactions = await _repository.getAllTransactions();
      _recentTransactions = await _repository.getRecentTransactions(limit: 5);
      _totalIncome = await _repository.getTotalIncome();
      _totalExpense = await _repository.getTotalExpense();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTransaction({
    required int amount,
    required String type,
    required int categoryId,
    required DateTime date,
    String? note,
  }) async {
    try {
      final tx = TransactionModel(
        amount: amount,
        type: type,
        categoryId: categoryId,
        date: date,
        note: note,
      );
      await _repository.insertTransaction(tx);
      await loadData();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTransaction(TransactionModel tx) async {
    try {
      await _repository.updateTransaction(tx);
      await loadData();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTransaction(int id) async {
    try {
      await _repository.deleteTransaction(id);
      await loadData();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAllTransactions() async {
    try {
      await _repository.deleteAllTransactions();
      await loadData();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Ringkasan pengeluaran per kategori untuk visualisasi & analytics
  Map<String, int> getExpenseByCategory() {
    final map = <String, int>{};
    for (final tx in _transactions.where((t) => t.type == AppConstants.typeExpense)) {
      final cat = tx.categoryName ?? 'Other';
      map[cat] = (map[cat] ?? 0) + tx.amount;
    }
    return map;
  }
}
