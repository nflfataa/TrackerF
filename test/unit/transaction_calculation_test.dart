import 'package:flutter_test/flutter_test.dart';
import 'package:tracker_f/data/models/transaction_model.dart';

void main() {
  group('Transaction Calculation Tests', () {
    test('Kalkulasi saldo selalu income dikurangi expense', () {
      final transactions = [
        TransactionModel(
          id: 1,
          amount: 2000000,
          type: 'income',
          categoryId: 101,
          date: DateTime.now(),
        ),
        TransactionModel(
          id: 2,
          amount: 500000,
          type: 'income',
          categoryId: 102,
          date: DateTime.now(),
        ),
        TransactionModel(
          id: 3,
          amount: 150000,
          type: 'expense',
          categoryId: 1,
          date: DateTime.now(),
        ),
        TransactionModel(
          id: 4,
          amount: 35000,
          type: 'expense',
          categoryId: 2,
          date: DateTime.now(),
        ),
      ];

      final totalIncome = transactions
          .where((t) => t.isIncome)
          .fold<int>(0, (sum, t) => sum + t.amount);

      final totalExpense = transactions
          .where((t) => t.isExpense)
          .fold<int>(0, (sum, t) => sum + t.amount);

      final balance = totalIncome - totalExpense;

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
          date: DateTime.now(),
        ),
        TransactionModel(
          id: 2,
          amount: 150000,
          type: 'expense',
          categoryId: 1,
          date: DateTime.now(),
        ),
      ];

      final totalIncome = transactions
          .where((t) => t.isIncome)
          .fold<int>(0, (sum, t) => sum + t.amount);

      final totalExpense = transactions
          .where((t) => t.isExpense)
          .fold<int>(0, (sum, t) => sum + t.amount);

      final balance = totalIncome - totalExpense;

      expect(balance, equals(-50000));
    });
  });
}
