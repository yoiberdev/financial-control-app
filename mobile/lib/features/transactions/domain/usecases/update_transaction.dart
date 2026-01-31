import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

/// Parámetros para actualizar una transacción
class UpdateTransactionParams {
  final String id;
  final TransactionType? type;
  final double? amount;
  final String? description;
  final String? categoryId;
  final DateTime? date;
  final bool? isRecurring;
  final RecurrenceFrequency? recurrenceFrequency;
  final DateTime? recurrenceEndDate;
  final String? notes;
  final List<String>? tags;

  const UpdateTransactionParams({
    required this.id,
    this.type,
    this.amount,
    this.description,
    this.categoryId,
    this.date,
    this.isRecurring,
    this.recurrenceFrequency,
    this.recurrenceEndDate,
    this.notes,
    this.tags,
  });
}

/// Caso de uso: Actualizar una transacción existente
class UpdateTransaction {
  final TransactionRepository _repository;

  UpdateTransaction(this._repository);

  Future<Either<Failure, Transaction>> call(UpdateTransactionParams params) async {
    // Validaciones
    if (params.amount != null && params.amount! <= 0) {
      return left(
        const Failure.validation(message: 'El monto debe ser mayor a 0'),
      );
    }

    if (params.description != null && params.description!.trim().isEmpty) {
      return left(
        const Failure.validation(message: 'La descripción es requerida'),
      );
    }

    // Obtener la transacción actual
    final existingResult = await _repository.getTransactionById(params.id);

    return existingResult.fold(
      (failure) => left(failure),
      (existing) {
        final updated = existing.copyWith(
          type: params.type,
          amount: params.amount,
          description: params.description?.trim(),
          categoryId: params.categoryId,
          date: params.date,
          isRecurring: params.isRecurring,
          recurrenceFrequency: params.recurrenceFrequency,
          recurrenceEndDate: params.recurrenceEndDate,
          notes: params.notes?.trim(),
          tags: params.tags,
          updatedAt: DateTime.now(),
          isSynced: false,
        );

        return _repository.updateTransaction(updated);
      },
    );
  }
}
