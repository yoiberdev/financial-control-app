import 'package:flutter/material.dart';

/// Representa una meta de ahorro
class Goal {
  final String id;
  final String name;
  final String? description;
  final double targetAmount;
  final double currentAmount;
  final DateTime? deadline;
  final String colorHex;
  final String iconName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;
  final bool isCompleted;
  final bool isDeleted;
  final List<GoalDeposit> deposits;

  const Goal({
    required this.id,
    required this.name,
    this.description,
    required this.targetAmount,
    required this.currentAmount,
    this.deadline,
    required this.colorHex,
    required this.iconName,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.isCompleted = false,
    this.isDeleted = false,
    this.deposits = const [],
  });

  // ═══════════════════════════════════════════════════════════════
  // Computed Properties
  // ═══════════════════════════════════════════════════════════════

  /// Porcentaje de progreso (0.0 - 1.0)
  double get progress {
    if (targetAmount <= 0) return 0;
    return (currentAmount / targetAmount).clamp(0.0, 1.0);
  }

  /// Porcentaje de progreso como entero (0 - 100)
  int get progressPercent => (progress * 100).round();

  /// Monto restante para completar la meta
  double get remainingAmount => (targetAmount - currentAmount).clamp(0, double.infinity);

  /// Color como objeto Color
  Color get color {
    try {
      final hex = colorHex.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return Colors.blue;
    }
  }

  /// Icono como IconData
  IconData get icon => _getIconFromName(iconName);

  /// Está completada?
  bool get hasReachedTarget => currentAmount >= targetAmount;

  /// Días restantes hasta la fecha límite
  int? get daysRemaining {
    if (deadline == null) return null;
    final now = DateTime.now();
    if (deadline!.isBefore(now)) return 0;
    return deadline!.difference(now).inDays;
  }

  /// Está vencida?
  bool get isOverdue {
    if (deadline == null) return false;
    return deadline!.isBefore(DateTime.now()) && !hasReachedTarget;
  }

  /// Monto sugerido mensual para alcanzar la meta
  double? get suggestedMonthlyAmount {
    if (deadline == null || hasReachedTarget) return null;
    final monthsRemaining = daysRemaining! / 30;
    if (monthsRemaining <= 0) return remainingAmount;
    return remainingAmount / monthsRemaining;
  }

  /// Estado de la meta
  GoalStatus get status {
    if (isDeleted) return GoalStatus.deleted;
    if (hasReachedTarget || isCompleted) return GoalStatus.completed;
    if (isOverdue) return GoalStatus.overdue;
    if (progress >= 0.75) return GoalStatus.almostThere;
    if (progress >= 0.5) return GoalStatus.onTrack;
    if (progress > 0) return GoalStatus.inProgress;
    return GoalStatus.notStarted;
  }

  // ═══════════════════════════════════════════════════════════════
  // Methods
  // ═══════════════════════════════════════════════════════════════

  /// Crea una copia con los cambios especificados
  Goal copyWith({
    String? id,
    String? name,
    String? description,
    double? targetAmount,
    double? currentAmount,
    DateTime? deadline,
    String? colorHex,
    String? iconName,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
    bool? isCompleted,
    bool? isDeleted,
    List<GoalDeposit>? deposits,
  }) {
    return Goal(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      deadline: deadline ?? this.deadline,
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName ?? this.iconName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      isCompleted: isCompleted ?? this.isCompleted,
      isDeleted: isDeleted ?? this.isDeleted,
      deposits: deposits ?? this.deposits,
    );
  }

  /// Deposita un monto a la meta
  Goal deposit(double amount, {String? note}) {
    final newDeposit = GoalDeposit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      goalId: id,
      amount: amount,
      type: GoalDepositType.deposit,
      note: note,
      date: DateTime.now(),
    );

    return copyWith(
      currentAmount: currentAmount + amount,
      updatedAt: DateTime.now(),
      isSynced: false,
      isCompleted: (currentAmount + amount) >= targetAmount,
      deposits: [...deposits, newDeposit],
    );
  }

  /// Retira un monto de la meta
  Goal withdraw(double amount, {String? note}) {
    final newWithdraw = GoalDeposit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      goalId: id,
      amount: amount,
      type: GoalDepositType.withdrawal,
      note: note,
      date: DateTime.now(),
    );

    return copyWith(
      currentAmount: (currentAmount - amount).clamp(0, double.infinity),
      updatedAt: DateTime.now(),
      isSynced: false,
      isCompleted: false,
      deposits: [...deposits, newWithdraw],
    );
  }

  /// Marca como eliminada
  Goal markAsDeleted() {
    return copyWith(
      isDeleted: true,
      updatedAt: DateTime.now(),
      isSynced: false,
    );
  }

  static IconData _getIconFromName(String name) {
    final icons = {
      'vacation': Icons.beach_access_rounded,
      'car': Icons.directions_car_rounded,
      'home': Icons.home_rounded,
      'education': Icons.school_rounded,
      'emergency': Icons.health_and_safety_rounded,
      'investment': Icons.trending_up_rounded,
      'shopping': Icons.shopping_bag_rounded,
      'gift': Icons.card_giftcard_rounded,
      'travel': Icons.flight_rounded,
      'electronics': Icons.devices_rounded,
      'wedding': Icons.favorite_rounded,
      'baby': Icons.child_care_rounded,
      'retirement': Icons.elderly_rounded,
      'business': Icons.business_center_rounded,
      'other': Icons.savings_rounded,
    };
    return icons[name.toLowerCase()] ?? Icons.savings_rounded;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Goal && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Estado de la meta
enum GoalStatus {
  notStarted,
  inProgress,
  onTrack,
  almostThere,
  completed,
  overdue,
  deleted;

  String get displayName {
    switch (this) {
      case GoalStatus.notStarted:
        return 'Sin iniciar';
      case GoalStatus.inProgress:
        return 'En progreso';
      case GoalStatus.onTrack:
        return 'En camino';
      case GoalStatus.almostThere:
        return 'Casi listo';
      case GoalStatus.completed:
        return 'Completada';
      case GoalStatus.overdue:
        return 'Vencida';
      case GoalStatus.deleted:
        return 'Eliminada';
    }
  }

  Color get color {
    switch (this) {
      case GoalStatus.notStarted:
        return Colors.grey;
      case GoalStatus.inProgress:
        return Colors.blue;
      case GoalStatus.onTrack:
        return Colors.teal;
      case GoalStatus.almostThere:
        return Colors.orange;
      case GoalStatus.completed:
        return Colors.green;
      case GoalStatus.overdue:
        return Colors.red;
      case GoalStatus.deleted:
        return Colors.grey;
    }
  }
}

/// Representa un depósito o retiro de una meta
class GoalDeposit {
  final String id;
  final String goalId;
  final double amount;
  final GoalDepositType type;
  final String? note;
  final DateTime date;

  const GoalDeposit({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.type,
    this.note,
    required this.date,
  });

  double get signedAmount =>
      type == GoalDepositType.deposit ? amount : -amount;
}

/// Tipo de movimiento en la meta
enum GoalDepositType {
  deposit,
  withdrawal;

  bool get isDeposit => this == GoalDepositType.deposit;
  bool get isWithdrawal => this == GoalDepositType.withdrawal;
}

/// Resumen de todas las metas
class GoalsSummary {
  final double totalSaved;
  final double totalTarget;
  final int totalGoals;
  final int completedGoals;
  final int activeGoals;

  const GoalsSummary({
    required this.totalSaved,
    required this.totalTarget,
    required this.totalGoals,
    required this.completedGoals,
    required this.activeGoals,
  });

  double get overallProgress {
    if (totalTarget <= 0) return 0;
    return (totalSaved / totalTarget).clamp(0.0, 1.0);
  }

  int get overallProgressPercent => (overallProgress * 100).round();

  factory GoalsSummary.fromGoals(List<Goal> goals) {
    final activeGoals = goals.where((g) => !g.isDeleted && !g.isCompleted);
    final completedGoals = goals.where((g) => g.isCompleted && !g.isDeleted);

    return GoalsSummary(
      totalSaved: goals.fold(0, (sum, g) => sum + g.currentAmount),
      totalTarget: goals.fold(0, (sum, g) => sum + g.targetAmount),
      totalGoals: goals.length,
      completedGoals: completedGoals.length,
      activeGoals: activeGoals.length,
    );
  }
}

/// Filtro para metas
class GoalFilter {
  final GoalStatus? status;
  final bool includeCompleted;
  final bool includeDeleted;

  const GoalFilter({
    this.status,
    this.includeCompleted = false,
    this.includeDeleted = false,
  });

  static const empty = GoalFilter();
  static const active = GoalFilter(includeCompleted: false);
  static const all = GoalFilter(includeCompleted: true);
}
