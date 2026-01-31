import '../../../../core/constants/enums.dart';
import '../../domain/entities/budget.dart';

/// Modelo para almacenamiento local de presupuestos
/// Se usa con Hive como Map<String, dynamic>
class BudgetHiveModel {
  final String id;
  final String name;
  final double limit;
  final String? categoryId;
  final String period;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;
  final bool isDeleted;

  const BudgetHiveModel({
    required this.id,
    required this.name,
    required this.limit,
    this.categoryId,
    required this.period,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.isDeleted = false,
  });

  /// Convierte a Map para almacenar en Hive
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'limit': limit,
      'categoryId': categoryId,
      'period': period,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isSynced': isSynced,
      'isDeleted': isDeleted,
    };
  }

  /// Crea desde Map almacenado en Hive
  factory BudgetHiveModel.fromMap(Map<String, dynamic> map) {
    return BudgetHiveModel(
      id: map['id'] as String,
      name: map['name'] as String,
      limit: (map['limit'] as num).toDouble(),
      categoryId: map['categoryId'] as String?,
      period: map['period'] as String? ?? 'MONTHLY',
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      isSynced: map['isSynced'] as bool? ?? false,
      isDeleted: map['isDeleted'] as bool? ?? false,
    );
  }

  /// Convierte a entidad de dominio
  Budget toEntity() {
    return Budget(
      id: id,
      name: name,
      limit: limit,
      categoryId: categoryId,
      period: BudgetPeriod.fromString(period),
      createdAt: createdAt,
      updatedAt: updatedAt,
      isSynced: isSynced,
      isDeleted: isDeleted,
    );
  }

  /// Crea desde entidad de dominio
  factory BudgetHiveModel.fromEntity(Budget entity) {
    return BudgetHiveModel(
      id: entity.id,
      name: entity.name,
      limit: entity.limit,
      categoryId: entity.categoryId,
      period: entity.period.value,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isSynced: entity.isSynced,
      isDeleted: entity.isDeleted,
    );
  }

  /// Crea una copia con cambios
  BudgetHiveModel copyWith({
    String? id,
    String? name,
    double? limit,
    String? categoryId,
    String? period,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
    bool? isDeleted,
  }) {
    return BudgetHiveModel(
      id: id ?? this.id,
      name: name ?? this.name,
      limit: limit ?? this.limit,
      categoryId: categoryId ?? this.categoryId,
      period: period ?? this.period,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
