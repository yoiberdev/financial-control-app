import '../../domain/entities/transaction.dart';

/// DTO para transacciones desde/hacia la API
class TransactionDto {
  final String id;
  final String type; // 'expense' | 'income'
  final double amount;
  final String description;
  final String categoryId;
  final String date; // ISO 8601
  final bool isRecurring;
  final String? recurrenceFrequency;
  final String? recurrenceEndDate;
  final String? parentTransactionId;
  final String? notes;
  final List<String> tags;
  final String createdAt;
  final String updatedAt;
  final bool isDeleted;

  const TransactionDto({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.categoryId,
    required this.date,
    required this.isRecurring,
    this.recurrenceFrequency,
    this.recurrenceEndDate,
    this.parentTransactionId,
    this.notes,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

  /// Crea un DTO desde JSON de la API
  factory TransactionDto.fromJson(Map<String, dynamic> json) {
    return TransactionDto(
      id: json['id'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      categoryId: json['categoryId'] as String? ?? json['category_id'] as String,
      date: json['date'] as String,
      isRecurring: json['isRecurring'] as bool? ?? json['is_recurring'] as bool? ?? false,
      recurrenceFrequency: json['recurrenceFrequency'] as String? ?? json['recurrence_frequency'] as String?,
      recurrenceEndDate: json['recurrenceEndDate'] as String? ?? json['recurrence_end_date'] as String?,
      parentTransactionId: json['parentTransactionId'] as String? ?? json['parent_transaction_id'] as String?,
      notes: json['notes'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      createdAt: json['createdAt'] as String? ?? json['created_at'] as String,
      updatedAt: json['updatedAt'] as String? ?? json['updated_at'] as String,
      isDeleted: json['isDeleted'] as bool? ?? json['is_deleted'] as bool? ?? false,
    );
  }

  /// Convierte a JSON para enviar a la API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'description': description,
      'categoryId': categoryId,
      'date': date,
      'isRecurring': isRecurring,
      if (recurrenceFrequency != null) 'recurrenceFrequency': recurrenceFrequency,
      if (recurrenceEndDate != null) 'recurrenceEndDate': recurrenceEndDate,
      if (parentTransactionId != null) 'parentTransactionId': parentTransactionId,
      if (notes != null) 'notes': notes,
      'tags': tags,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isDeleted': isDeleted,
    };
  }

  /// Convierte a entidad de dominio
  Transaction toEntity() {
    return Transaction(
      id: id,
      type: type == 'expense' ? TransactionType.expense : TransactionType.income,
      amount: amount,
      description: description,
      categoryId: categoryId,
      date: DateTime.parse(date),
      isRecurring: isRecurring,
      recurrenceFrequency: _parseRecurrenceFrequency(recurrenceFrequency),
      recurrenceEndDate: recurrenceEndDate != null ? DateTime.parse(recurrenceEndDate!) : null,
      parentTransactionId: parentTransactionId,
      notes: notes,
      tags: tags,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
      isSynced: true, // Viene del servidor, está sincronizado
      isDeleted: isDeleted,
    );
  }

  /// Crea un DTO desde una entidad de dominio
  factory TransactionDto.fromEntity(Transaction entity) {
    return TransactionDto(
      id: entity.id,
      type: entity.type.isExpense ? 'expense' : 'income',
      amount: entity.amount,
      description: entity.description,
      categoryId: entity.categoryId,
      date: entity.date.toIso8601String(),
      isRecurring: entity.isRecurring,
      recurrenceFrequency: entity.recurrenceFrequency?.name,
      recurrenceEndDate: entity.recurrenceEndDate?.toIso8601String(),
      parentTransactionId: entity.parentTransactionId,
      notes: entity.notes,
      tags: entity.tags,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
      isDeleted: entity.isDeleted,
    );
  }

  static RecurrenceFrequency? _parseRecurrenceFrequency(String? value) {
    if (value == null) return null;
    return RecurrenceFrequency.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RecurrenceFrequency.monthly,
    );
  }
}

/// DTO para respuesta de lista de transacciones
class TransactionListResponse {
  final List<TransactionDto> transactions;
  final int total;
  final int page;
  final int limit;

  const TransactionListResponse({
    required this.transactions,
    required this.total,
    required this.page,
    required this.limit,
  });

  factory TransactionListResponse.fromJson(Map<String, dynamic> json) {
    return TransactionListResponse(
      transactions: (json['data'] as List<dynamic>?)
              ?.map((e) => TransactionDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 20,
    );
  }
}

/// DTO para resumen de transacciones
class TransactionSummaryDto {
  final double totalIncome;
  final double totalExpense;
  final int transactionCount;
  final Map<String, double> byCategory;

  const TransactionSummaryDto({
    required this.totalIncome,
    required this.totalExpense,
    required this.transactionCount,
    required this.byCategory,
  });

  factory TransactionSummaryDto.fromJson(Map<String, dynamic> json) {
    return TransactionSummaryDto(
      totalIncome: (json['totalIncome'] as num?)?.toDouble() ?? 0,
      totalExpense: (json['totalExpense'] as num?)?.toDouble() ?? 0,
      transactionCount: json['transactionCount'] as int? ?? 0,
      byCategory: (json['byCategory'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toDouble()),
          ) ??
          {},
    );
  }
}
