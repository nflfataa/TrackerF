import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color, IconData;
import '../core/constants/app_constants.dart';
import '../core/utils/date_formatter.dart';
import '../data/models/transaction_model.dart';
import '../data/repositories/transaction_repository.dart';

enum AnalyticsPeriod { week, month, year }

class AnalyticsBarBucket {
  final String label;
  final int amount;
  const AnalyticsBarBucket({required this.label, required this.amount});
}

class CategoryExpenseSummary {
  final String name;
  final int amount;
  final double percentage;
  final IconData iconData;
  final Color color;

  const CategoryExpenseSummary({
    required this.name,
    required this.amount,
    required this.percentage,
    required this.iconData,
    required this.color,
  });
}

class ExpenseAnalyticsData {
  final int totalExpense;
  final double? deltaPercent;
  final List<AnalyticsBarBucket> bars;
  final List<CategoryExpenseSummary> topCategories;
  final String rangeLabel;

  const ExpenseAnalyticsData({
    required this.totalExpense,
    required this.deltaPercent,
    required this.bars,
    required this.topCategories,
    required this.rangeLabel,
  });
}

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
  DateTime? _selectedDate;
  bool _isLoading = false;
  String? _errorMessage;

  List<TransactionModel> get transactions => _transactions;
  List<TransactionModel> get recentTransactions => _recentTransactions;
  int get totalIncome => _totalIncome;
  int get totalExpense => _totalExpense;

  /// Saldo keseluruhan selalu dihitung dari totalIncome - totalExpense
  int get balance => _totalIncome - _totalExpense;

  /// Tanggal filter aktif (null berarti menampilkan semua waktu)
  DateTime? get selectedDate => _selectedDate;
  bool get isDateFiltered => _selectedDate != null;

  /// Daftar transaksi sesuai tanggal yang dipilih (atau semua jika tidak difilter)
  List<TransactionModel> get filteredTransactions =>
      filterByDate(_transactions, _selectedDate);

  /// Daftar transaksi untuk Dashboard: semua transaksi di tanggal terpilih,
  /// atau maksimal 5 transaksi terbaru jika menampilkan semua waktu
  List<TransactionModel> get dashboardTransactions =>
      _selectedDate != null ? filteredTransactions : _recentTransactions;

  /// Total pemasukan untuk tampilan aktif (sesuai tanggal terpilih atau keseluruhan)
  int get displayTotalIncome => _selectedDate != null
      ? calculateTotalIncome(filteredTransactions)
      : _totalIncome;

  /// Total pengeluaran untuk tampilan aktif (sesuai tanggal terpilih atau keseluruhan)
  int get displayTotalExpense => _selectedDate != null
      ? calculateTotalExpense(filteredTransactions)
      : _totalExpense;

  /// Saldo untuk tampilan aktif (selalu dihitung dari pemasukan - pengeluaran)
  int get displayBalance => displayTotalIncome - displayTotalExpense;

  /// Arus kas bersih bulan berjalan (pemasukan - pengeluaran bulan ini)
  int get currentMonthNet => calculateMonthNet(_transactions, DateTime.now());

  /// Tanggal transaksi paling baru untuk keterangan pembaruan yang jujur
  DateTime? get lastUpdatedDate =>
      _transactions.isNotEmpty ? _transactions.first.date : null;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setSelectedDate(DateTime? date) {
    _selectedDate = date != null ? DateFormatter.dateOnly(date) : null;
    notifyListeners();
  }

  void selectToday() {
    setSelectedDate(DateTime.now());
  }

  void clearSelectedDate() {
    if (_selectedDate == null) return;
    _selectedDate = null;
    notifyListeners();
  }

  void selectPreviousDay() {
    final base = _selectedDate ?? DateFormatter.dateOnly(DateTime.now());
    setSelectedDate(base.subtract(const Duration(days: 1)));
  }

  void selectNextDay() {
    final base = _selectedDate ?? DateFormatter.dateOnly(DateTime.now());
    setSelectedDate(base.add(const Duration(days: 1)));
  }

  /// Filter daftar transaksi aktif berdasarkan tipe ('all', 'income', 'expense')
  List<TransactionModel> getFilteredTransactions({String typeFilter = 'all'}) {
    return filterByType(filteredTransactions, typeFilter);
  }

  // --- Helper kalkulasi murni (mudah diuji di unit test) ---

  static List<TransactionModel> filterByDate(
    List<TransactionModel> list,
    DateTime? date,
  ) {
    if (date == null) return list;
    return list.where((tx) => DateFormatter.isSameDay(tx.date, date)).toList();
  }

  static List<TransactionModel> filterByType(
    List<TransactionModel> list,
    String typeFilter,
  ) {
    if (typeFilter == AppConstants.typeExpense) {
      return list.where((tx) => tx.isExpense).toList();
    }
    if (typeFilter == AppConstants.typeIncome) {
      return list.where((tx) => tx.isIncome).toList();
    }
    return list;
  }

  static int calculateTotalIncome(List<TransactionModel> list) {
    return list
        .where((tx) => tx.isIncome)
        .fold<int>(0, (sum, tx) => sum + tx.amount);
  }

  static int calculateTotalExpense(List<TransactionModel> list) {
    return list
        .where((tx) => tx.isExpense)
        .fold<int>(0, (sum, tx) => sum + tx.amount);
  }

  static int calculateBalance(List<TransactionModel> list) {
    return calculateTotalIncome(list) - calculateTotalExpense(list);
  }

  static int calculateMonthNet(
    List<TransactionModel> list,
    DateTime referenceMonth,
  ) {
    final monthly = list.where(
      (tx) =>
          tx.date.year == referenceMonth.year &&
          tx.date.month == referenceMonth.month,
    );
    var net = 0;
    for (final tx in monthly) {
      net += tx.isIncome ? tx.amount : -tx.amount;
    }
    return net;
  }

  /// Kelompokkan daftar transaksi terurut berdasarkan hari kalender
  static List<MapEntry<DateTime, List<TransactionModel>>> groupByDate(
    List<TransactionModel> list,
  ) {
    final groups = <DateTime, List<TransactionModel>>{};
    for (final tx in list) {
      final dayKey = DateFormatter.dateOnly(tx.date);
      groups.putIfAbsent(dayKey, () => <TransactionModel>[]).add(tx);
    }
    return groups.entries.toList();
  }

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

  /// Hitung data analitik pengeluaran 6 periode terakhir + kategori teratas
  ExpenseAnalyticsData getExpenseAnalytics({
    required AnalyticsPeriod period,
    DateTime? referenceDate,
  }) {
    return buildExpenseAnalytics(
      _transactions,
      period: period,
      referenceDate: referenceDate ?? DateTime.now(),
    );
  }

  static ExpenseAnalyticsData buildExpenseAnalytics(
    List<TransactionModel> transactions, {
    required AnalyticsPeriod period,
    required DateTime referenceDate,
  }) {
    const shortMonths = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final expenses = transactions.where((t) => t.isExpense).toList();
    final ref = DateFormatter.dateOnly(referenceDate);

    DateTime startOfBucket(int offsetBack) {
      switch (period) {
        case AnalyticsPeriod.week:
          final monday = ref.subtract(Duration(days: ref.weekday - 1));
          return monday.subtract(Duration(days: offsetBack * 7));
        case AnalyticsPeriod.month:
          return DateTime(ref.year, ref.month - offsetBack, 1);
        case AnalyticsPeriod.year:
          return DateTime(ref.year - offsetBack, 1, 1);
      }
    }

    DateTime endOfBucket(DateTime start) {
      switch (period) {
        case AnalyticsPeriod.week:
          return start.add(const Duration(days: 7));
        case AnalyticsPeriod.month:
          return DateTime(start.year, start.month + 1, 1);
        case AnalyticsPeriod.year:
          return DateTime(start.year + 1, 1, 1);
      }
    }

    String labelOfBucket(DateTime start) {
      switch (period) {
        case AnalyticsPeriod.week:
          return '${start.day}/${start.month}';
        case AnalyticsPeriod.month:
          return shortMonths[start.month - 1];
        case AnalyticsPeriod.year:
          return '${start.year}';
      }
    }

    int sumRange(DateTime start, DateTime end) {
      var sum = 0;
      for (final tx in expenses) {
        final d = DateFormatter.dateOnly(tx.date);
        if (!d.isBefore(start) && d.isBefore(end)) sum += tx.amount;
      }
      return sum;
    }

    final bars = <AnalyticsBarBucket>[];
    for (var i = 5; i >= 0; i--) {
      final s = startOfBucket(i);
      bars.add(AnalyticsBarBucket(
        label: labelOfBucket(s),
        amount: sumRange(s, endOfBucket(s)),
      ));
    }

    final currentStart = startOfBucket(0);
    final currentEnd = endOfBucket(currentStart);
    final prevStart = startOfBucket(1);
    final currentExpenses = expenses.where((tx) {
      final d = DateFormatter.dateOnly(tx.date);
      return !d.isBefore(currentStart) && d.isBefore(currentEnd);
    }).toList();

    final totalExpense = currentExpenses.fold<int>(0, (s, tx) => s + tx.amount);
    final prevExpense = sumRange(prevStart, currentStart);
    final deltaPercent = prevExpense > 0
        ? ((totalExpense - prevExpense) / prevExpense) * 100
        : null;

    final grouped = <String, _CategoryAcc>{};
    for (final tx in currentExpenses) {
      final name = tx.categoryName ?? 'Lainnya';
      final acc = grouped.putIfAbsent(
        name,
        () => _CategoryAcc(iconData: tx.iconData, color: tx.categoryColor),
      );
      acc.amount += tx.amount;
    }

    final topCategories = grouped.entries.map((e) {
      final pct = totalExpense > 0 ? (e.value.amount / totalExpense) * 100 : 0.0;
      return CategoryExpenseSummary(
        name: e.key,
        amount: e.value.amount,
        percentage: pct,
        iconData: e.value.iconData,
        color: e.value.color,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    return ExpenseAnalyticsData(
      totalExpense: totalExpense,
      deltaPercent: deltaPercent,
      bars: bars,
      topCategories: topCategories,
      rangeLabel: '${bars.first.label} - ${bars.last.label}',
    );
  }
}

class _CategoryAcc {
  int amount = 0;
  final IconData iconData;
  final Color color;
  _CategoryAcc({required this.iconData, required this.color});
}
