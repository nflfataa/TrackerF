import 'package:flutter/material.dart';

/// Palet warna resmi TrackerF sesuai design.md
class AppColors {
  AppColors._();

  // Warna Inti (Emerald Calm Fintech v2.0 sesuai design.md)
  static const Color primary = Color(0xFF045C4A); // Hijau zamrud primer
  static const Color primaryDeep = Color(0xFF025544); // Kartu saldo & banner keamanan
  static const Color primaryPressed = Color(0xFF034437);
  static const Color primarySoft = Color(0xFFDFF4ED); // Latar lembut mint-emerald
  static const Color primaryTint = Color(0xFFEAF7F2);
  static const Color primaryDark = Color(0xFF025544);
  static const Color background = Color(0xFFF5FAF8); // Latar kanvas mint pucat
  static const Color surface = Color(0xFFFFFFFF); // Kartu, bottom nav
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryMuted = Color(0xFFC9E5DC);

  // Teks & Divider
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color divider = Color(0xFFE5E7EB);
  static const Color disabled = Color(0xFFD1D5DB);

  // Status Finansial
  static const Color income = Color(0xFF16A34A); // Hijau pemasukan
  static const Color incomeSoft = Color(0xFFDCFCE7);
  static const Color expense = Color(0xFFE11D48); // Merah/Rose pengeluaran
  static const Color expenseSoft = Color(0xFFFFE4E6);

  // Bayangan
  static const Color shadow = Color(0x0F000000); // 6% black

  // Aksen Kategori (sesuai referensi image.png)
  static const Color accentGreen = Color(0xFF16A34A);
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color accentBlue = Color(0xFF2563EB);
  static const Color accentMagenta = Color(0xFFD946EF);
  static const Color accentTeal = Color(0xFF0D9488);
  static const Color accentPurple = Color(0xFF8A2BE2);
  static const Color accentOrange = Color(0xFFF97316);
  static const Color accentEmerald = Color(0xFF10B981);
  static const Color accentIndigo = Color(0xFF6366F1);
  static const Color accentSky = Color(0xFF0284C7);
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color accentRose = Color(0xFFF43F5E);

  // Soft shadows
  static List<BoxShadow> get softShadow => [
        const BoxShadow(
          color: Color(0x0A000000),
          offset: Offset(0, 4),
          blurRadius: 16,
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> get cardShadow => [
        const BoxShadow(
          color: Color(0x0F000000),
          offset: Offset(0, 6),
          blurRadius: 20,
          spreadRadius: 0,
        ),
      ];
}
