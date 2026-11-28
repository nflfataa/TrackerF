import 'package:flutter/material.dart';

/// Model Kategori sesuai skema prd.md section 10
class CategoryModel {
  final int? id;
  final String name;
  final int iconCode;
  final String type; // 'income' atau 'expense'
  final int colorHex;

  const CategoryModel({
    this.id,
    required this.name,
    required this.iconCode,
    required this.type,
    this.colorHex = 0xFF8A2BE2,
  });

  /// Mendapatkan IconData Material dari iconCode
  IconData get iconData => IconData(iconCode, fontFamily: 'MaterialIcons');

  /// Mendapatkan Color dari colorHex
  Color get color => Color(colorHex);

  CategoryModel copyWith({
    int? id,
    String? name,
    int? iconCode,
    String? type,
    int? colorHex,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCode: iconCode ?? this.iconCode,
      type: type ?? this.type,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'icon_code': iconCode,
      'type': type,
      'color_hex': colorHex,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      iconCode: map['icon_code'] as int,
      type: map['type'] as String,
      colorHex: map['color_hex'] as int? ?? 0xFF8A2BE2,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          iconCode == other.iconCode &&
          type == other.type &&
          colorHex == other.colorHex;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      iconCode.hashCode ^
      type.hashCode ^
      colorHex.hashCode;
}
