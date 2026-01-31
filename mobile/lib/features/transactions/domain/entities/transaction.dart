import 'package:equatable/equatable.dart';

/// Tipo de transacción
enum TransactionType {
  expense,
  income;

  bool get isExpense => this == TransactionType.expense;
  bool get isIncome => this == TransactionType.income;
}

/// Frecuencia de recurrencia
enum RecurrenceFrequency {
  daily,
  weekly,
  biweekly,
  monthly,
  yearly;

  String get displayName {
    switch (this) {
      case RecurrenceFrequency.daily:
        return 'Diario';
      case RecurrenceFrequency.weekly:
        return 'Semanal';
      case RecurrenceFrequency.biweekly:
        return 'Quincenal';
      case RecurrenceFrequency.monthly:
        return 'Mensual';
      case RecurrenceFrequency.yearly:
        return 'Anual';
    }
  }
}

/// Entidad unificada para gastos e ingresos
class Transaction extends Equatable {
  final String id;
  final TransactionType type;
  final double amount;
  final String description;
  final String categoryId;
  final DateTime date;
  final bool isRecurring;
  final RecurrenceFrequency? recurrenceFrequency;
  final DateTime? recurrenceEndDate;
  final String? parentTransactionId; // Para transacciones generadas por recurrencia
  final String? notes;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;
  final bool isDeleted; // Soft delete para sync

  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.categoryId,
    required this.date,
    this.isRecurring = false,
    this.recurrenceFrequency,
    this.recurrenceEndDate,
    this.parentTransactionId,
    this.notes,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.isDeleted = false,
  });

  /// Monto con signo (negativo para gastos, positivo para ingresos)
  double get signedAmount => type.isExpense ? -amount : amount;

  /// Es una transacción hija (generada por recurrencia)
  bool get isChildTransaction => parentTransactionId != null;

  /// Crea una copia con cambios
  Transaction copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    String? description,
    String? categoryId,
    DateTime? date,
    bool? isRecurring,
    RecurrenceFrequency? recurrenceFrequency,
    DateTime? recurrenceEndDate,
    String? parentTransactionId,
    String? notes,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
    bool? isDeleted,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrenceFrequency: recurrenceFrequency ?? this.recurrenceFrequency,
      recurrenceEndDate: recurrenceEndDate ?? this.recurrenceEndDate,
      parentTransactionId: parentTransactionId ?? this.parentTransactionId,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  /// Marca como sincronizado
  Transaction markAsSynced() => copyWith(isSynced: true);

  /// Marca como eliminado (soft delete)
  Transaction markAsDeleted() => copyWith(
        isDeleted: true,
        updatedAt: DateTime.now(),
        isSynced: false,
      );

  /// Marca como pendiente de sincronización
  Transaction markAsUnsycned() => copyWith(
        isSynced: false,
        updatedAt: DateTime.now(),
      );

  @override
  List<Object?> get props => [
        id,
        type,
        amount,
        description,
        categoryId,
        date,
        isRecurring,
        recurrenceFrequency,
        recurrenceEndDate,
        parentTransactionId,
        notes,
        tags,
        createdAt,
        updatedAt,
        isSynced,
        isDeleted,
      ];
}

/// Filtros para consultas de transacciones
class TransactionFilter extends Equatable {
  final TransactionType? type;
  final String? categoryId;
  final DateTime? startDate;
  final DateTime? endDate;
  final double? minAmount;
  final double? maxAmount;
  final bool? isRecurring;
  final List<String>? tags;
  final String? searchQuery;
  final bool includeDeleted;

  const TransactionFilter({
    this.type,
    this.categoryId,
    this.startDate,
    this.endDate,
    this.minAmount,
    this.maxAmount,
    this.isRecurring,
    this.tags,
    this.searchQuery,
    this.includeDeleted = false,
  });

  /// Filtro vacío (sin filtros)
  static const empty = TransactionFilter();

  /// Filtro para el mes actual
  factory TransactionFilter.currentMonth() {
    final now = DateTime.now();
    return TransactionFilter(
      startDate: DateTime(now.year, now.month, 1),
      endDate: DateTime(now.year, now.month + 1, 0, 23, 59, 59),
    );
  }

  /// Filtro solo gastos
  factory TransactionFilter.expensesOnly() {
    return const TransactionFilter(type: TransactionType.expense);
  }

  /// Filtro solo ingresos
  factory TransactionFilter.incomesOnly() {
    return const TransactionFilter(type: TransactionType.income);
  }

  TransactionFilter copyWith({
    TransactionType? type,
    String? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    double? minAmount,
    double? maxAmount,
    bool? isRecurring,
    List<String>? tags,
    String? searchQuery,
    bool? includeDeleted,
  }) {
    return TransactionFilter(
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
      isRecurring: isRecurring ?? this.isRecurring,
      tags: tags ?? this.tags,
      searchQuery: searchQuery ?? this.searchQuery,
      includeDeleted: includeDeleted ?? this.includeDeleted,
    );
  }

  @override
  List<Object?> get props => [
        type,
        categoryId,
        startDate,
        endDate,
        minAmount,
        maxAmount,
        isRecurring,
        tags,
        searchQuery,
        includeDeleted,
      ];
}

/// Resumen de transacciones
class TransactionSummary extends Equatable {
  final double totalIncome;
  final double totalExpense;
  final int transactionCount;
  final Map<String, double> byCategory;

  const TransactionSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.transactionCount,
    this.byCategory = const {},
  });

  double get balance => totalIncome - totalExpense;
  double get savingsRate =>
      totalIncome > 0 ? (balance / totalIncome) * 100 : 0;

  static const empty = TransactionSummary(
    totalIncome: 0,
    totalExpense: 0,
    transactionCount: 0,
  );

  @override
  List<Object?> get props => [
        totalIncome,
        totalExpense,
        transactionCount,
        byCategory,
      ];
}
