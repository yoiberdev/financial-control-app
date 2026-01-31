import 'package:flutter/material.dart';

import '../../../../core/constants/enums.dart';

/// Estado de un presupuesto según el % gastado
enum BudgetStatus {
  normal,
  warning,
  exceeded;

  String get displayName {
    switch (this) {
      case BudgetStatus.normal:
        return 'Normal';
      case BudgetStatus.warning:
        return 'Atención';
      case BudgetStatus.exceeded:
        return 'Excedido';
    }
  }

  Color get color {
    switch (this) {
      case BudgetStatus.normal:
        return Colors.green;
      case BudgetStatus.warning:
        return Colors.amber;
      case BudgetStatus.exceeded:
        return Colors.red;
    }
  }

  /// M3 container background color (soft)
  Color containerColor(ColorScheme colors) {
    switch (this) {
      case BudgetStatus.normal:
        return colors.primaryContainer;
      case BudgetStatus.warning:
        return colors.tertiaryContainer;
      case BudgetStatus.exceeded:
        return colors.errorContainer;
    }
  }

  /// M3 on-container foreground color
  Color onContainerColor(ColorScheme colors) {
    switch (this) {
      case BudgetStatus.normal:
        return colors.onPrimaryContainer;
      case BudgetStatus.warning:
        return colors.onTertiaryContainer;
      case BudgetStatus.exceeded:
        return colors.onErrorContainer;
    }
  }

  IconData get icon {
    switch (this) {
      case BudgetStatus.normal:
        return Icons.check_circle_rounded;
      case BudgetStatus.warning:
        return Icons.warning_rounded;
      case BudgetStatus.exceeded:
        return Icons.error_rounded;
    }
  }
}

/// Representa un presupuesto
class Budget {
  final String id;
  final String name;
  final double limit;
  final String? categoryId;
  final BudgetPeriod period;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;
  final bool isDeleted;

  const Budget({
    required this.id,
    required this.name,
    required this.limit,
    this.categoryId,
    this.period = BudgetPeriod.monthly,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.isDeleted = false,
  });

  // ═══════════════════════════════════════════════════════════════
  // Computed Properties (requieren `spent` externo)
  // ═══════════════════════════════════════════════════════════════

  /// Porcentaje usado (0.0 - ∞), requiere gasto real externo
  double percentageUsed(double spent) {
    if (limit <= 0) return 0;
    return spent / limit;
  }

  /// Estado del presupuesto según el gasto real
  BudgetStatus status(double spent) {
    final pct = percentageUsed(spent);
    if (pct >= 1.0) return BudgetStatus.exceeded;
    if (pct >= 0.8) return BudgetStatus.warning;
    return BudgetStatus.normal;
  }

  /// Monto restante (puede ser negativo si excede)
  double remainingAmount(double spent) => limit - spent;

  /// Porcentaje clamped para progress bar (0.0 - 1.0)
  double progressClamped(double spent) {
    return percentageUsed(spent).clamp(0.0, 1.0);
  }

  /// Porcentaje como entero (0 - 100+)
  int percentageInt(double spent) => (percentageUsed(spent) * 100).round();

  /// Es un presupuesto general (sin categoría)?
  bool get isGeneral => categoryId == null || categoryId!.isEmpty;

  // ═══════════════════════════════════════════════════════════════
  // Methods
  // ═══════════════════════════════════════════════════════════════

  Budget copyWith({
    String? id,
    String? name,
    double? limit,
    String? categoryId,
    BudgetPeriod? period,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
    bool? isDeleted,
  }) {
    return Budget(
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

  /// Marca como eliminado (soft delete)
  Budget markAsDeleted() {
    return copyWith(
      isDeleted: true,
      updatedAt: DateTime.now(),
      isSynced: false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Budget && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Filtro para presupuestos
class BudgetFilter {
  final BudgetPeriod? period;
  final bool includeDeleted;

  const BudgetFilter({
    this.period,
    this.includeDeleted = false,
  });

  static const empty = BudgetFilter();
  static const active = BudgetFilter(includeDeleted: false);
  static const all = BudgetFilter(includeDeleted: true);
}
