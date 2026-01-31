import 'package:flutter/material.dart';

import '../../domain/entities/category.dart';

/// Modelo Hive para persistencia local de categorías
class CategoryHiveModel {
  final String id;
  final String name;
  final int colorValue;
  final int? iconCodePoint;
  final String? iconFontFamily;
  final String type; // 'expense', 'income', 'both'
  final bool isDefault;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  const CategoryHiveModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.iconCodePoint,
    this.iconFontFamily,
    required this.type,
    this.isDefault = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  /// Convierte de Map (Hive) a CategoryHiveModel
  factory CategoryHiveModel.fromMap(Map<String, dynamic> map) {
    return CategoryHiveModel(
      id: map['id'] as String,
      name: map['name'] as String,
      colorValue: map['colorValue'] as int,
      iconCodePoint: map['iconCodePoint'] as int?,
      iconFontFamily: map['iconFontFamily'] as String?,
      type: map['type'] as String? ?? 'expense',
      isDefault: map['isDefault'] as bool? ?? false,
      isActive: map['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      isSynced: map['isSynced'] as bool? ?? false,
    );
  }

  /// Convierte a Map para Hive
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'colorValue': colorValue,
      'iconCodePoint': iconCodePoint,
      'iconFontFamily': iconFontFamily,
      'type': type,
      'isDefault': isDefault,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  /// Convierte a entidad de dominio
  Category toEntity() {
    return Category(
      id: id,
      name: name,
      color: Color(colorValue),
      icon: iconCodePoint != null
          ? IconData(iconCodePoint!, fontFamily: iconFontFamily)
          : null,
      type: _parseType(type),
      isDefault: isDefault,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Crea desde entidad de dominio
  factory CategoryHiveModel.fromEntity(Category entity, {bool isSynced = false}) {
    return CategoryHiveModel(
      id: entity.id,
      name: entity.name,
      colorValue: entity.color.value,
      iconCodePoint: entity.icon?.codePoint,
      iconFontFamily: entity.icon?.fontFamily,
      type: entity.type.name,
      isDefault: entity.isDefault,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isSynced: isSynced,
    );
  }

  CategoryHiveModel copyWith({
    String? id,
    String? name,
    int? colorValue,
    int? iconCodePoint,
    String? iconFontFamily,
    String? type,
    bool? isDefault,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return CategoryHiveModel(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      iconFontFamily: iconFontFamily ?? this.iconFontFamily,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  static CategoryType _parseType(String value) {
    switch (value) {
      case 'income':
        return CategoryType.income;
      case 'both':
        return CategoryType.both;
      default:
        return CategoryType.expense;
    }
  }
}

/// DTO para respuestas de la API
class CategoryDto {
  final String id;
  final String name;
  final String color; // Hex string: "#RRGGBB"
  final String? icon;
  final String type;
  final bool isDefault;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;

  const CategoryDto({
    required this.id,
    required this.name,
    required this.color,
    this.icon,
    this.type = 'expense',
    this.isDefault = false,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryDto.fromJson(Map<String, dynamic> json) {
    return CategoryDto(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      color: json['color'] as String? ?? '#808080',
      icon: json['icon'] as String?,
      type: json['type'] as String? ?? 'expense',
      isDefault: json['isDefault'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color,
      if (icon != null) 'icon': icon,
      'type': type,
      'isDefault': isDefault,
      'isActive': isActive,
    };
  }

  /// Convierte a entidad de dominio
  Category toEntity() {
    final now = DateTime.now();
    return Category(
      id: id,
      name: name,
      color: _parseColor(color),
      icon: null, // El backend no maneja iconos por ahora
      type: CategoryHiveModel._parseType(type),
      isDefault: isDefault,
      isActive: isActive,
      createdAt: createdAt != null ? DateTime.parse(createdAt!) : now,
      updatedAt: updatedAt != null ? DateTime.parse(updatedAt!) : now,
    );
  }

  /// Crea desde entidad de dominio
  factory CategoryDto.fromEntity(Category entity) {
    return CategoryDto(
      id: entity.id,
      name: entity.name,
      color: '#${entity.color.value.toRadixString(16).substring(2)}',
      icon: null,
      type: entity.type.name,
      isDefault: entity.isDefault,
      isActive: entity.isActive,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
    );
  }

  static Color _parseColor(String hexColor) {
    try {
      final hex = hexColor.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return Colors.grey;
    }
  }
}
