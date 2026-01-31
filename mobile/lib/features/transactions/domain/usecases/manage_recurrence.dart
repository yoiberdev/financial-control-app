import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

/// Caso de uso: Detener recurrencia de una transacción
class StopRecurrence {
  final TransactionRepository _repository;

  StopRecurrence(this._repository);

  Future<Either<Failure, Transaction>> call(String id) {
    return _repository.stopRecurrence(id);
  }
}

/// Caso de uso: Obtener transacciones recurrentes activas
class GetActiveRecurringTransactions {
  final TransactionRepository _repository;

  GetActiveRecurringTransactions(this._repository);

  Future<Either<Failure, List<Transaction>>> call() {
    return _repository.getActiveRecurringTransactions();
  }
}

/// Caso de uso: Generar transacciones pendientes de recurrencias
class GeneratePendingRecurrences {
  final TransactionRepository _repository;

  GeneratePendingRecurrences(this._repository);

  Future<Either<Failure, List<Transaction>>> call() {
    return _repository.generatePendingRecurrences();
  }
}
