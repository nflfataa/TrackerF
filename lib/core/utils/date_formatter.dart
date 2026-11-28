import 'package:intl/intl.dart';

/// Formatter tanggal dan waktu konsisten dengan format ISO 8601
class DateFormatter {
  DateFormatter._();

  /// Format: 28 Nov 2026
  static String formatDate(DateTime date) {
    return DateFormat('d MMM yyyy', 'id_ID').format(date);
  }

  /// Format relatif: "Hari Ini", "Kemarin", atau "28 Nov 2026"
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);

    final diffDays = today.difference(target).inDays;

    if (diffDays == 0) {
      return 'Hari Ini';
    } else if (diffDays == 1) {
      return 'Kemarin';
    } else if (diffDays == -1) {
      return 'Besok';
    } else {
      return formatDate(date);
    }
  }

  /// Format jam: 14:30
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  /// Format lengkap: 28 Nov 2026, 14:30
  static String formatDateTime(DateTime date) {
    return '${formatDate(date)}, ${formatTime(date)}';
  }

  /// Konversi ke string ISO 8601 untuk penyimpanan di SQLite
  static String toIso(DateTime date) {
    return date.toIso8601String();
  }

  /// Parse dari string ISO 8601
  static DateTime fromIso(String isoString) {
    return DateTime.tryParse(isoString) ?? DateTime.now();
  }
}
