import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Entidad de dominio para Categoría
/// 
/// Representa una categoría de transacciones (gastos o ingresos).
/// Las categorías ayudan a clasificar y agrupar transacciones.
class Category extends Equatable {
  final String id;
  final String name;
  final Color color;
  final IconData? icon;
  final CategoryType type;
  final bool isDefault;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Category({
    required this.id,
    required this.name,
    required this.color,
    this.icon,
    this.type = CategoryType.expense,
    this.isDefault = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Crea una categoría con valores por defecto para campos de tiempo
  factory Category.create({
    required String id,
    required String name,
    required Color color,
    IconData? icon,
    CategoryType type = CategoryType.expense,
    bool isDefault = false,
  }) {
    final now = DateTime.now();
    return Category(
      id: id,
      name: name,
      color: color,
      icon: icon,
      type: type,
      isDefault: isDefault,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Copia la categoría con cambios opcionales
  Category copyWith({
    String? id,
    String? name,
    Color? color,
    IconData? icon,
    CategoryType? type,
    bool? isDefault,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        color,
        icon,
        type,
        isDefault,
        isActive,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() => 'Category(id: $id, name: $name, type: $type)';
}

/// Tipo de categoría
enum CategoryType {
  expense,
  income,
  both;

  bool get isExpense => this == CategoryType.expense || this == CategoryType.both;
  bool get isIncome => this == CategoryType.income || this == CategoryType.both;

  String get displayName {
    switch (this) {
      case CategoryType.expense:
        return 'Gasto';
      case CategoryType.income:
        return 'Ingreso';
      case CategoryType.both:
        return 'Ambos';
    }
  }
}
