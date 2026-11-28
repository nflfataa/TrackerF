import 'package:flutter/material.dart';
import '../../core/utils/date_formatter.dart';

/// Model Transaksi sesuai skema prd.md section 10
class TransactionModel {
  final int? id;
  final int amount; // Rupiah integer utuh
  final String type; // 'income' atau 'expense'
  final int categoryId;
  final DateTime date;
  final String? note;

  // Field join opsional untuk rendering UI yang cepat
  final String? categoryName;
  final int? categoryIconCode;
  final int? categoryColorHex;

  const TransactionModel({
    this.id,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
    this.note,
    this.categoryName,
    this.categoryIconCode,
    this.categoryColorHex,
  });

  IconData get iconData => IconData(
        categoryIconCode ?? Icons.category_rounded.codePoint,
        fontFamily: 'MaterialIcons',
      );

  Color get categoryColor => Color(categoryColorHex ?? 0xFF8A2BE2);

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';

  TransactionModel copyWith({
    int? id,
    int? amount,
    String? type,
    int? categoryId,
    DateTime? date,
    String? note,
    String? categoryName,
    int? categoryIconCode,
    int? categoryColorHex,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
      categoryName: categoryName ?? this.categoryName,
      categoryIconCode: categoryIconCode ?? this.categoryIconCode,
      categoryColorHex: categoryColorHex ?? this.categoryColorHex,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'amount': amount,
      'type': type,
      'category_id': categoryId,
      'date': DateFormatter.toIso(date),
      'note': note,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    DateTime parsedDate;
    final rawDate = map['date'];
    if (rawDate is String) {
      parsedDate = DateFormatter.fromIso(rawDate);
    } else {
      parsedDate = DateTime.now();
    }

    return TransactionModel(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toInt(),
      type: map['type'] as String,
      categoryId: map['category_id'] as int,
      date: parsedDate,
      note: map['note'] as String?,
      categoryName: map['category_name'] as String?,
      categoryIconCode: map['category_icon_code'] as int?,
      categoryColorHex: map['category_color_hex'] as int?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          amount == other.amount &&
          type == other.type &&
          categoryId == other.categoryId &&
          date == other.date &&
          note == other.note;

  @override
  int get hashCode =>
      id.hashCode ^
      amount.hashCode ^
      type.hashCode ^
      categoryId.hashCode ^
      date.hashCode ^
      note.hashCode;
}
