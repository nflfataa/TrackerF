import 'package:flutter/material.dart';
import '../../data/models/category_model.dart';
import 'app_constants.dart';

/// Seed data kategori default sesuai prd.md dan visual referensi image.png
class DefaultCategories {
  DefaultCategories._();

  static List<CategoryModel> get defaultExpenseCategories => [
        CategoryModel(
          id: 1,
          name: 'Groceries',
          iconCode: Icons.local_grocery_store_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFF16A34A, // Green
        ),
        CategoryModel(
          id: 2,
          name: 'Travel',
          iconCode: Icons.flight_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFF06B6D4, // Cyan
        ),
        CategoryModel(
          id: 3,
          name: 'Car',
          iconCode: Icons.directions_car_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFF2563EB, // Blue
        ),
        CategoryModel(
          id: 4,
          name: 'Home',
          iconCode: Icons.home_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFFD946EF, // Magenta
        ),
        CategoryModel(
          id: 5,
          name: 'Insurances',
          iconCode: Icons.verified_user_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFF0D9488, // Teal
        ),
        CategoryModel(
          id: 6,
          name: 'Education',
          iconCode: Icons.menu_book_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFF8A2BE2, // Purple
        ),
        CategoryModel(
          id: 7,
          name: 'Marketing',
          iconCode: Icons.campaign_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFFF97316, // Orange
        ),
        CategoryModel(
          id: 8,
          name: 'Shopping',
          iconCode: Icons.shopping_bag_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFF10B981, // Emerald
        ),
        CategoryModel(
          id: 9,
          name: 'Internet',
          iconCode: Icons.wifi_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFF8B5CF6, // Violet
        ),
        CategoryModel(
          id: 10,
          name: 'Water',
          iconCode: Icons.water_drop_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFF0284C7, // Sky Blue
        ),
        CategoryModel(
          id: 11,
          name: 'Rent',
          iconCode: Icons.vpn_key_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFFEA580C, // Amber-Orange
        ),
        CategoryModel(
          id: 12,
          name: 'Gym',
          iconCode: Icons.fitness_center_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFFF59E0B, // Amber
        ),
        CategoryModel(
          id: 13,
          name: 'Subscription',
          iconCode: Icons.notifications_active_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFF7C3AED, // Purple
        ),
        CategoryModel(
          id: 14,
          name: 'Vacation',
          iconCode: Icons.beach_access_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFF059669, // Forest Green
        ),
        CategoryModel(
          id: 15,
          name: 'Other',
          iconCode: Icons.grid_view_rounded.codePoint,
          type: AppConstants.typeExpense,
          colorHex: 0xFF6B7280, // Grey
        ),
      ];

  static List<CategoryModel> get defaultIncomeCategories => [
        CategoryModel(
          id: 101,
          name: 'Allowance',
          iconCode: Icons.account_balance_wallet_rounded.codePoint,
          type: AppConstants.typeIncome,
          colorHex: 0xFF16A34A,
        ),
        CategoryModel(
          id: 102,
          name: 'Salary',
          iconCode: Icons.payments_rounded.codePoint,
          type: AppConstants.typeIncome,
          colorHex: 0xFF2563EB,
        ),
        CategoryModel(
          id: 103,
          name: 'Scholarship',
          iconCode: Icons.school_rounded.codePoint,
          type: AppConstants.typeIncome,
          colorHex: 0xFF8A2BE2,
        ),
        CategoryModel(
          id: 104,
          name: 'Gift',
          iconCode: Icons.card_giftcard_rounded.codePoint,
          type: AppConstants.typeIncome,
          colorHex: 0xFFD946EF,
        ),
        CategoryModel(
          id: 105,
          name: 'Investment',
          iconCode: Icons.trending_up_rounded.codePoint,
          type: AppConstants.typeIncome,
          colorHex: 0xFF06B6D4,
        ),
        CategoryModel(
          id: 106,
          name: 'Other',
          iconCode: Icons.savings_rounded.codePoint,
          type: AppConstants.typeIncome,
          colorHex: 0xFFF59E0B,
        ),
      ];
}
