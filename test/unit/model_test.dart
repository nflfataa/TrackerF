import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tracker_f/data/models/category_model.dart';
import 'package:tracker_f/data/models/transaction_model.dart';

void main() {
  group('Model Serialization Tests', () {
    test('CategoryModel toMap() & fromMap() konsisten', () {
      const category = CategoryModel(
        id: 1,
        name: 'Groceries',
        iconCode: 58742,
        type: 'expense',
        colorHex: 0xFF16A34A,
      );

      final map = category.toMap();
      expect(map['name'], equals('Groceries'));
      expect(map['icon_code'], equals(58742));
      expect(map['type'], equals('expense'));
      expect(map['color_hex'], equals(0xFF16A34A));

      final fromMap = CategoryModel.fromMap(map);
      expect(fromMap.id, equals(1));
      expect(fromMap.name, equals('Groceries'));
      expect(fromMap.iconCode, equals(58742));
      expect(fromMap.type, equals('expense'));
      expect(fromMap.colorHex, equals(0xFF16A34A));
    });

    test('TransactionModel toMap() & fromMap() konsisten', () {
      final now = DateTime(2026, 11, 28, 10, 30, 0);
      final tx = TransactionModel(
        id: 42,
        amount: 250000,
        type: 'expense',
        categoryId: 1,
        date: now,
        note: 'Makan siang bareng teman',
      );

      final map = tx.toMap();
      expect(map['amount'], equals(250000));
      expect(map['type'], equals('expense'));
      expect(map['category_id'], equals(1));
      expect(map['note'], equals('Makan siang bareng teman'));

      final fromMap = TransactionModel.fromMap(map);
      expect(fromMap.id, equals(42));
      expect(fromMap.amount, equals(250000));
      expect(fromMap.type, equals('expense'));
      expect(fromMap.categoryId, equals(1));
      expect(fromMap.note, equals('Makan siang bareng teman'));
      expect(fromMap.date.year, equals(now.year));
      expect(fromMap.date.month, equals(now.month));
      expect(fromMap.date.day, equals(now.day));
    });

    test('TransactionModel copyWith() berfungsi dengan benar', () {
      final tx = TransactionModel(
        id: 1,
        amount: 50000,
        type: 'expense',
        categoryId: 2,
        date: DateTime.now(),
      );

      final updated = tx.copyWith(amount: 75000, note: 'Revisi nominal');
      expect(updated.id, equals(1));
      expect(updated.amount, equals(75000));
      expect(updated.note, equals('Revisi nominal'));
      expect(updated.categoryId, equals(2));
    });
  });
}
