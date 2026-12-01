import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Formatter mata uang Rupiah sesuai aturan prd.md dan design.md
/// Format: "Rp 1.250.000", tanpa desimal, nominal disimpan sebagai integer utuh.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Format angka integer ke string Rupiah: misal 185000 -> "Rp 185.000"
  static String format(int amount) {
    return _formatter.format(amount).trim();
  }

  /// Format dengan tanda +/- sesuai tipe: misal + Rp 500.000 atau - Rp 25.000
  static String formatWithSign(int amount, String type) {
    final formatted = format(amount.abs());
    if (type == AppConstants.typeIncome) {
      return '+ $formatted';
    } else {
      return '- $formatted';
    }
  }

  /// Format selisih/delta bertanda: + Rp 320.500, - Rp 45.000, atau Rp 0
  static String formatSignedDelta(int amount) {
    if (amount > 0) {
      return '+ ${format(amount)}';
    } else if (amount < 0) {
      return '- ${format(amount.abs())}';
    }
    return format(0);
  }

  /// Format angka murni tanpa awalan "Rp " untuk input numpad
  static String formatNumberOnly(int amount) {
    if (amount == 0) return '0';
    final raw = NumberFormat('#,###', 'id_ID').format(amount);
    return raw;
  }

  /// Parse dari string input mentah (misal "185.000" atau "Rp 185.000") ke int
  static int parse(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return 0;
    return int.tryParse(cleaned) ?? 0;
  }
}
