import '../../domain/entities/recurring_pattern.dart';
import '../../domain/entities/transaction.dart';

/// Modelo para almacenamiento local de patrones recurrentes
/// Se usa con Hive como Map<String, dynamic> (sin codegen)
class RecurringPatternHiveModel {
  final String id;
  final String estimatedName;
  final String? categoryId;
  final String type;
  final double averageAmount;
  final double minAmount;
  final double maxAmount;
  final String detectedFrequency;
  final DateTime lastOccurrence;
  final DateTime nextEstimatedDate;
  final int occurrenceCount;
  final List<String> transactionIds;
  final bool isActive;
  final bool isDismissed;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RecurringPatternHiveModel({
    required this.id,
    required this.estimatedName,
    this.categoryId,
    required this.type,
    required this.averageAmount,
    required this.minAmount,
    required this.maxAmount,
    required this.detectedFrequency,
    required this.lastOccurrence,
    required this.nextEstimatedDate,
    required this.occurrenceCount,
    this.transactionIds = const [],
    this.isActive = true,
    this.isDismissed = false,
    required this.createdAt,
    required this.updatedAt,
  });

  // ═══════════════════════════════════════════════════════════════
  // Map Serialization (para Hive)
  // ═══════════════════════════════════════════════════════════════

  /// Convierte a Map para almacenar en Hive
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'estimatedName': estimatedName,
      'categoryId': categoryId,
      'type': type,
      'averageAmount': averageAmount,
      'minAmount': minAmount,
      'maxAmount': maxAmount,
      'detectedFrequency': detectedFrequency,
      'lastOccurrence': lastOccurrence.toIso8601String(),
      'nextEstimatedDate': nextEstimatedDate.toIso8601String(),
      'occurrenceCount': occurrenceCount,
      'transactionIds': transactionIds,
      'isActive': isActive,
      'isDismissed': isDismissed,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Crea desde Map almacenado en Hive
  factory RecurringPatternHiveModel.fromMap(Map<String, dynamic> map) {
    return RecurringPatternHiveModel(
      id: map['id'] as String,
      estimatedName: map['estimatedName'] as String,
      categoryId: map['categoryId'] as String?,
      type: map['type'] as String,
      averageAmount: (map['averageAmount'] as num).toDouble(),
      minAmount: (map['minAmount'] as num).toDouble(),
      maxAmount: (map['maxAmount'] as num).toDouble(),
      detectedFrequency: map['detectedFrequency'] as String,
      lastOccurrence: DateTime.parse(map['lastOccurrence'] as String),
      nextEstimatedDate: DateTime.parse(map['nextEstimatedDate'] as String),
      occurrenceCount: map['occurrenceCount'] as int,
      transactionIds: List<String>.from(map['transactionIds'] ?? []),
      isActive: map['isActive'] as bool? ?? true,
      isDismissed: map['isDismissed'] as bool? ?? false,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Entity Conversion
  // ═══════════════════════════════════════════════════════════════

  /// Convierte a entidad de dominio
  RecurringPattern toEntity() {
    return RecurringPattern(
      id: id,
      estimatedName: estimatedName,
      categoryId: categoryId,
      type: _parseTransactionType(type),
      averageAmount: averageAmount,
      minAmount: minAmount,
      maxAmount: maxAmount,
      detectedFrequency: _parseFrequency(detectedFrequency),
      lastOccurrence: lastOccurrence,
      nextEstimatedDate: nextEstimatedDate,
      occurrenceCount: occurrenceCount,
      transactionIds: transactionIds,
      isActive: isActive,
      isDismissed: isDismissed,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Crea desde entidad de dominio
  factory RecurringPatternHiveModel.fromEntity(RecurringPattern entity) {
    return RecurringPatternHiveModel(
      id: entity.id,
      estimatedName: entity.estimatedName,
      categoryId: entity.categoryId,
      type: entity.type.name,
      averageAmount: entity.averageAmount,
      minAmount: entity.minAmount,
      maxAmount: entity.maxAmount,
      detectedFrequency: entity.detectedFrequency.name,
      lastOccurrence: entity.lastOccurrence,
      nextEstimatedDate: entity.nextEstimatedDate,
      occurrenceCount: entity.occurrenceCount,
      transactionIds: entity.transactionIds,
      isActive: entity.isActive,
      isDismissed: entity.isDismissed,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // CopyWith
  // ═══════════════════════════════════════════════════════════════

  RecurringPatternHiveModel copyWith({
    String? id,
    String? estimatedName,
    String? categoryId,
    String? type,
    double? averageAmount,
    double? minAmount,
    double? maxAmount,
    String? detectedFrequency,
    DateTime? lastOccurrence,
    DateTime? nextEstimatedDate,
    int? occurrenceCount,
    List<String>? transactionIds,
    bool? isActive,
    bool? isDismissed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RecurringPatternHiveModel(
      id: id ?? this.id,
      estimatedName: estimatedName ?? this.estimatedName,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      averageAmount: averageAmount ?? this.averageAmount,
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
      detectedFrequency: detectedFrequency ?? this.detectedFrequency,
      lastOccurrence: lastOccurrence ?? this.lastOccurrence,
      nextEstimatedDate: nextEstimatedDate ?? this.nextEstimatedDate,
      occurrenceCount: occurrenceCount ?? this.occurrenceCount,
      transactionIds: transactionIds ?? this.transactionIds,
      isActive: isActive ?? this.isActive,
      isDismissed: isDismissed ?? this.isDismissed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Helpers privados
  // ═══════════════════════════════════════════════════════════════

  static TransactionType _parseTransactionType(String value) {
    return TransactionType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TransactionType.expense,
    );
  }

  static RecurrenceFrequency _parseFrequency(String value) {
    return RecurrenceFrequency.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RecurrenceFrequency.monthly,
    );
  }
}
