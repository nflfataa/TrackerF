import 'package:flutter_test/flutter_test.dart';
import 'package:tracker_f/core/constants/app_constants.dart';
import 'package:tracker_f/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter Tests', () {
    test('format() memformat nominal rupiah dengan benar', () {
      expect(CurrencyFormatter.format(0), contains('0'));
      expect(CurrencyFormatter.format(185000), contains('185.000'));
      expect(CurrencyFormatter.format(1250000), contains('1.250.000'));
      expect(CurrencyFormatter.format(50000000), contains('50.000.000'));
    });

    test('formatWithSign() menyertakan tanda + untuk income dan - untuk expense', () {
      final incomeFormatted = CurrencyFormatter.formatWithSign(
        500000,
        AppConstants.typeIncome,
      );
      final expenseFormatted = CurrencyFormatter.formatWithSign(
        25000,
        AppConstants.typeExpense,
      );

      expect(incomeFormatted, startsWith('+'));
      expect(incomeFormatted, contains('500.000'));

      expect(expenseFormatted, startsWith('-'));
      expect(expenseFormatted, contains('25.000'));
    });

    test('formatSignedDelta() memformat surplus, defisit, dan nol dengan jelas', () {
      expect(CurrencyFormatter.formatSignedDelta(320500), startsWith('+'));
      expect(CurrencyFormatter.formatSignedDelta(320500), contains('320.500'));
      expect(CurrencyFormatter.formatSignedDelta(-45000), startsWith('-'));
      expect(CurrencyFormatter.formatSignedDelta(-45000), contains('45.000'));
      expect(CurrencyFormatter.formatSignedDelta(0), contains('0'));
    });

    test('parse() membersihkan simbol dan mengembalikan integer murni', () {
      expect(CurrencyFormatter.parse('185.000'), equals(185000));
      expect(CurrencyFormatter.parse('Rp 1.250.000'), equals(1250000));
      expect(CurrencyFormatter.parse(''), equals(0));
      expect(CurrencyFormatter.parse('abc'), equals(0));
    });
  });
}
