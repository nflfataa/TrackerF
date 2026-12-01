/// Formatter tanggal dan waktu konsisten dengan format ISO 8601 (100% offline)
class DateFormatter {
  DateFormatter._();

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _shortDays = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  /// Cek apakah dua DateTime berada pada hari kalender yang sama
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Normalisasi DateTime menjadi awal hari (00:00:00)
  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Format: 28 Nov 2026
  static String formatDate(DateTime date) {
    return '${date.day} ${_shortMonths[date.month - 1]} ${date.year}';
  }

  /// Format dengan hari: Sab, 28 Nov 2026
  static String formatDayDate(DateTime date) {
    return '${_shortDays[date.weekday - 1]}, ${formatDate(date)}';
  }

  /// Format relatif: "Hari Ini", "Kemarin", atau "28 Nov 2026"
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = dateOnly(now);
    final target = dateOnly(date);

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
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Format lengkap: 28 Nov 2026, 14:30
  static String formatDateTime(DateTime date) {
    return '${formatDate(date)}, ${formatTime(date)}';
  }

  /// Format keterangan pembaruan untuk kartu saldo
  static String formatUpdatedLabel(DateTime? lastDate) {
    if (lastDate == null) {
      return 'Belum ada transaksi';
    }
    final relative = formatRelative(lastDate);
    if (relative == 'Hari Ini') {
      return 'Diperbarui hari ini';
    } else if (relative == 'Kemarin') {
      return 'Diperbarui kemarin';
    }
    return 'Diperbarui $relative';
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
