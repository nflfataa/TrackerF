import 'package:flutter_test/flutter_test.dart';
import 'package:tracker_f/core/utils/date_formatter.dart';
import 'package:tracker_f/data/models/transaction_model.dart';
import 'package:tracker_f/providers/transaction_provider.dart';

void main() {
  group('Transaction Calculation Tests', () {
    test('Kalkulasi saldo selalu income dikurangi expense', () {
      final transactions = [
        TransactionModel(
          id: 1,
          amount: 2000000,
          type: 'income',
          categoryId: 101,
          date: DateTime(2026, 11, 28, 9, 0),
        ),
        TransactionModel(
          id: 2,
          amount: 500000,
          type: 'income',
          categoryId: 102,
          date: DateTime(2026, 11, 28, 12, 0),
        ),
        TransactionModel(
          id: 3,
          amount: 150000,
          type: 'expense',
          categoryId: 1,
          date: DateTime(2026, 11, 28, 13, 0),
        ),
        TransactionModel(
          id: 4,
          amount: 35000,
          type: 'expense',
          categoryId: 2,
          date: DateTime(2026, 11, 28, 18, 0),
        ),
      ];

      final totalIncome =
          TransactionProvider.calculateTotalIncome(transactions);
      final totalExpense =
          TransactionProvider.calculateTotalExpense(transactions);
      final balance = TransactionProvider.calculateBalance(transactions);

      expect(totalIncome, equals(2500000));
      expect(totalExpense, equals(185000));
      expect(balance, equals(2315000));
    });

    test('Kalkulasi saldo menangani kondisi pengeluaran melebihi pemasukan', () {
      final transactions = [
        TransactionModel(
          id: 1,
          amount: 100000,
          type: 'income',
          categoryId: 101,
          date: DateTime(2026, 11, 28, 10, 0),
        ),
        TransactionModel(
          id: 2,
          amount: 150000,
          type: 'expense',
          categoryId: 1,
          date: DateTime(2026, 11, 28, 15, 0),
        ),
      ];

      expect(TransactionProvider.calculateBalance(transactions), equals(-50000));
    });

    test('Filter per tanggal menghitung saldo, pemasukan, dan pengeluaran tepat untuk hari yang dipilih', () {
      final transactions = [
        TransactionModel(
          id: 1,
          amount: 350000,
          type: 'income',
          categoryId: 101,
          date: DateTime(2026, 12, 1, 8, 0),
        ),
        TransactionModel(
          id: 2,
          amount: 28000,
          type: 'expense',
          categoryId: 1,
          date: DateTime(2026, 12, 1, 12, 40),
        ),
        TransactionModel(
          id: 3,
          amount: 18000,
          type: 'expense',
          categoryId: 2,
          date: DateTime(2026, 12, 1, 16, 15),
        ),
        TransactionModel(
          id: 4,
          amount: 250000,
          type: 'income',
          categoryId: 102,
          date: DateTime(2026, 11, 30, 14, 5),
        ),
        TransactionModel(
          id: 5,
          amount: 74500,
          type: 'expense',
          categoryId: 3,
          date: DateTime(2026, 11, 30, 19, 20),
        ),
      ];

      final dec1 = TransactionProvider.filterByDate(
        transactions,
        DateTime(2026, 12, 1),
      );
      expect(dec1.length, equals(3));
      expect(TransactionProvider.calculateTotalIncome(dec1), equals(350000));
      expect(TransactionProvider.calculateTotalExpense(dec1), equals(46000));
      expect(TransactionProvider.calculateBalance(dec1), equals(304000));

      final nov30 = TransactionProvider.filterByDate(
        transactions,
        DateTime(2026, 11, 30),
      );
      expect(nov30.length, equals(2));
      expect(TransactionProvider.calculateTotalIncome(nov30), equals(250000));
      expect(TransactionProvider.calculateTotalExpense(nov30), equals(74500));
      expect(TransactionProvider.calculateBalance(nov30), equals(175500));

      final emptyDay = TransactionProvider.filterByDate(
        transactions,
        DateTime(2026, 11, 25),
      );
      expect(emptyDay, isEmpty);
      expect(TransactionProvider.calculateBalance(emptyDay), equals(0));
    });

    test('Pengelompokan transaksi per tanggal dan arus kas bersih bulanan bekerja benar', () {
      final transactions = [
        TransactionModel(
          id: 1,
          amount: 100000,
          type: 'income',
          categoryId: 101,
          date: DateTime(2026, 12, 1, 9, 0),
        ),
        TransactionModel(
          id: 2,
          amount: 25000,
          type: 'expense',
          categoryId: 1,
          date: DateTime(2026, 12, 1, 13, 0),
        ),
        TransactionModel(
          id: 3,
          amount: 40000,
          type: 'expense',
          categoryId: 1,
          date: DateTime(2026, 11, 30, 18, 0),
        ),
      ];

      final groups = TransactionProvider.groupByDate(transactions);
      expect(groups.length, equals(2));
      expect(DateFormatter.isSameDay(groups[0].key, DateTime(2026, 12, 1)), isTrue);
      expect(groups[0].value.length, equals(2));
      expect(DateFormatter.isSameDay(groups[1].key, DateTime(2026, 11, 30)), isTrue);
      expect(groups[1].value.length, equals(1));

      final decNet = TransactionProvider.calculateMonthNet(
        transactions,
        DateTime(2026, 12, 15),
      );
      expect(decNet, equals(75000));
    });

    test('Analitik pengeluaran menghitung 6 bulan, delta, dan kategori teratas', () {
      final transactions = [
        TransactionModel(
          id: 1,
          amount: 400000,
          type: 'expense',
          categoryId: 1,
          categoryName: 'Makan',
          date: DateTime(2026, 11, 12),
        ),
        TransactionModel(
          id: 2,
          amount: 100000,
          type: 'expense',
          categoryId: 2,
          categoryName: 'Transport',
          date: DateTime(2026, 11, 20),
        ),
        TransactionModel(
          id: 3,
          amount: 250000,
          type: 'expense',
          categoryId: 1,
          categoryName: 'Makan',
          date: DateTime(2026, 10, 15),
        ),
        TransactionModel(
          id: 4,
          amount: 900000,
          type: 'income',
          categoryId: 101,
          categoryName: 'Uang Saku',
          date: DateTime(2026, 11, 1),
        ),
      ];

      final analytics = TransactionProvider.buildExpenseAnalytics(
        transactions,
        period: AnalyticsPeriod.month,
        referenceDate: DateTime(2026, 11, 25),
      );

      expect(analytics.totalExpense, equals(500000));
      expect(analytics.deltaPercent, equals(100.0));
      expect(analytics.bars.length, equals(6));
      expect(analytics.bars.last.label, equals('Nov'));
      expect(analytics.bars.last.amount, equals(500000));
      expect(analytics.bars[4].amount, equals(250000));
      expect(analytics.topCategories.first.name, equals('Makan'));
      expect(analytics.topCategories.first.percentage, equals(80.0));
    });
  });
}
