import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

/// Parámetros para crear una transacción
class CreateTransactionParams {
  final TransactionType type;
  final double amount;
  final String description;
  final String categoryId;
  final DateTime date;
  final bool isRecurring;
  final RecurrenceFrequency? recurrenceFrequency;
  final DateTime? recurrenceEndDate;
  final String? notes;
  final List<String> tags;

  const CreateTransactionParams({
    required this.type,
    required this.amount,
    required this.description,
    required this.categoryId,
    required this.date,
    this.isRecurring = false,
    this.recurrenceFrequency,
    this.recurrenceEndDate,
    this.notes,
    this.tags = const [],
  });
}

/// Caso de uso: Crear una nueva transacción
class CreateTransaction {
  final TransactionRepository _repository;
  final Uuid _uuid;

  CreateTransaction(this._repository, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  Future<Either<Failure, Transaction>> call(CreateTransactionParams params) {
    // Validaciones de negocio
    if (params.amount <= 0) {
      return Future.value(
        left(const Failure.validation(message: 'El monto debe ser mayor a 0')),
      );
    }

    if (params.description.trim().isEmpty) {
      return Future.value(
        left(const Failure.validation(message: 'La descripción es requerida')),
      );
    }

    if (params.isRecurring && params.recurrenceFrequency == null) {
      return Future.value(
        left(const Failure.validation(
          message: 'Debe especificar la frecuencia de recurrencia',
        )),
      );
    }

    final now = DateTime.now();
    final transaction = Transaction(
      id: _uuid.v4(),
      type: params.type,
      amount: params.amount,
      description: params.description.trim(),
      categoryId: params.categoryId,
      date: params.date,
      isRecurring: params.isRecurring,
      recurrenceFrequency: params.recurrenceFrequency,
      recurrenceEndDate: params.recurrenceEndDate,
      notes: params.notes?.trim(),
      tags: params.tags,
      createdAt: now,
      updatedAt: now,
      isSynced: false,
    );

    return _repository.createTransaction(transaction);
  }
}
