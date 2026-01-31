import 'package:equatable/equatable.dart';

import 'transaction.dart';

/// Patrón recurrente detectado automáticamente
class RecurringPattern extends Equatable {
  final String id;
  final String estimatedName;
  final String? categoryId;
  final TransactionType type;
  final double averageAmount;
  final double minAmount;
  final double maxAmount;
  final RecurrenceFrequency detectedFrequency;
  final DateTime lastOccurrence;
  final DateTime nextEstimatedDate;
  final int occurrenceCount;
  final List<String> transactionIds;
  final bool isActive;
  final bool isDismissed;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RecurringPattern({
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
  // Computed Properties
  // ═══════════════════════════════════════════════════════════════

  /// Estimación mensual extrapolada según la frecuencia
  double get monthlyEstimate {
    switch (detectedFrequency) {
      case RecurrenceFrequency.daily:
        return averageAmount * 30;
      case RecurrenceFrequency.weekly:
        return averageAmount * 4.33;
      case RecurrenceFrequency.biweekly:
        return averageAmount * 2.17;
      case RecurrenceFrequency.monthly:
        return averageAmount;
      case RecurrenceFrequency.yearly:
        return averageAmount / 12;
    }
  }

  /// Días hasta la próxima ocurrencia estimada
  int get daysUntilNext {
    final now = DateTime.now();
    return nextEstimatedDate.difference(now).inDays;
  }

  /// Es un gasto recurrente?
  bool get isExpense => type == TransactionType.expense;

  /// Es un ingreso recurrente?
  bool get isIncome => type == TransactionType.income;

  // ═══════════════════════════════════════════════════════════════
  // Methods
  // ═══════════════════════════════════════════════════════════════

  RecurringPattern copyWith({
    String? id,
    String? estimatedName,
    String? categoryId,
    TransactionType? type,
    double? averageAmount,
    double? minAmount,
    double? maxAmount,
    RecurrenceFrequency? detectedFrequency,
    DateTime? lastOccurrence,
    DateTime? nextEstimatedDate,
    int? occurrenceCount,
    List<String>? transactionIds,
    bool? isActive,
    bool? isDismissed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RecurringPattern(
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

  @override
  List<Object?> get props => [
        id,
        estimatedName,
        categoryId,
        type,
        averageAmount,
        minAmount,
        maxAmount,
        detectedFrequency,
        lastOccurrence,
        nextEstimatedDate,
        occurrenceCount,
        transactionIds,
        isActive,
        isDismissed,
        createdAt,
        updatedAt,
      ];
}
