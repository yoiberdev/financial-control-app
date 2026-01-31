import 'package:hive/hive.dart';

import '../../domain/entities/transaction.dart';

part 'transaction_hive_model.g.dart';

/// Modelo Hive para almacenamiento local de transacciones
@HiveType(typeId: 0)
class TransactionHiveModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int type; // 0 = expense, 1 = income

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final String description;

  @HiveField(4)
  final String categoryId;

  @HiveField(5)
  final int date; // milliseconds since epoch

  @HiveField(6)
  final bool isRecurring;

  @HiveField(7)
  final int? recurrenceFrequency; // enum index

  @HiveField(8)
  final int? recurrenceEndDate; // milliseconds since epoch

  @HiveField(9)
  final String? parentTransactionId;

  @HiveField(10)
  final String? notes;

  @HiveField(11)
  final List<String> tags;

  @HiveField(12)
  final int createdAt; // milliseconds since epoch

  @HiveField(13)
  final int updatedAt; // milliseconds since epoch

  @HiveField(14)
  final bool isSynced;

  @HiveField(15)
  final bool isDeleted;

  TransactionHiveModel({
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
    required this.isSynced,
    required this.isDeleted,
  });

  /// Convierte a entidad de dominio
  Transaction toEntity() {
    return Transaction(
      id: id,
      type: type == 0 ? TransactionType.expense : TransactionType.income,
      amount: amount,
      description: description,
      categoryId: categoryId,
      date: DateTime.fromMillisecondsSinceEpoch(date),
      isRecurring: isRecurring,
      recurrenceFrequency: recurrenceFrequency != null
          ? RecurrenceFrequency.values[recurrenceFrequency!]
          : null,
      recurrenceEndDate: recurrenceEndDate != null
          ? DateTime.fromMillisecondsSinceEpoch(recurrenceEndDate!)
          : null,
      parentTransactionId: parentTransactionId,
      notes: notes,
      tags: tags,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt),
      isSynced: isSynced,
      isDeleted: isDeleted,
    );
  }

  /// Crea un modelo Hive desde una entidad de dominio
  factory TransactionHiveModel.fromEntity(Transaction entity) {
    return TransactionHiveModel(
      id: entity.id,
      type: entity.type.isExpense ? 0 : 1,
      amount: entity.amount,
      description: entity.description,
      categoryId: entity.categoryId,
      date: entity.date.millisecondsSinceEpoch,
      isRecurring: entity.isRecurring,
      recurrenceFrequency: entity.recurrenceFrequency?.index,
      recurrenceEndDate: entity.recurrenceEndDate?.millisecondsSinceEpoch,
      parentTransactionId: entity.parentTransactionId,
      notes: entity.notes,
      tags: entity.tags,
      createdAt: entity.createdAt.millisecondsSinceEpoch,
      updatedAt: entity.updatedAt.millisecondsSinceEpoch,
      isSynced: entity.isSynced,
      isDeleted: entity.isDeleted,
    );
  }
}
