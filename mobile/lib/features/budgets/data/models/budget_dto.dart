import '../../../../core/constants/enums.dart';
import '../../domain/entities/budget.dart';

/// DTO para presupuestos desde/hacia la API
class BudgetDto {
  final String id;
  final String name;
  final double limit;
  final String? categoryId;
  final String period;
  final String createdAt;
  final String updatedAt;
  final bool isDeleted;

  const BudgetDto({
    required this.id,
    required this.name,
    required this.limit,
    this.categoryId,
    required this.period,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

  /// Crea un DTO desde JSON de la API
  factory BudgetDto.fromJson(Map<String, dynamic> json) {
    return BudgetDto(
      id: json['id'] as String,
      name: json['name'] as String,
      limit: (json['limit'] as num? ?? json['amount'] as num).toDouble(),
      categoryId: json['categoryId'] as String? ?? json['category_id'] as String?,
      period: json['period'] as String? ?? 'MONTHLY',
      createdAt: json['createdAt'] as String? ?? json['created_at'] as String,
      updatedAt: json['updatedAt'] as String? ?? json['updated_at'] as String,
      isDeleted: json['isDeleted'] as bool? ?? json['is_deleted'] as bool? ?? false,
    );
  }

  /// Convierte a JSON para enviar a la API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'limit': limit,
      if (categoryId != null) 'categoryId': categoryId,
      'period': period,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isDeleted': isDeleted,
    };
  }

  /// Convierte a entidad de dominio
  Budget toEntity() {
    return Budget(
      id: id,
      name: name,
      limit: limit,
      categoryId: categoryId,
      period: BudgetPeriod.fromString(period),
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
      isSynced: true,
      isDeleted: isDeleted,
    );
  }

  /// Crea un DTO desde una entidad de dominio
  factory BudgetDto.fromEntity(Budget entity) {
    return BudgetDto(
      id: entity.id,
      name: entity.name,
      limit: entity.limit,
      categoryId: entity.categoryId,
      period: entity.period.value,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
      isDeleted: entity.isDeleted,
    );
  }
}
