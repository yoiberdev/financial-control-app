import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

/// Caso de uso: Sincronizar transacciones con el servidor
class SyncTransactions {
  final TransactionRepository _repository;

  SyncTransactions(this._repository);

  Future<Either<Failure, void>> call() {
    return _repository.syncTransactions();
  }
}

/// Caso de uso: Obtener transacciones pendientes de sincronización
class GetUnsyncedTransactions {
  final TransactionRepository _repository;

  GetUnsyncedTransactions(this._repository);

  Future<Either<Failure, List<Transaction>>> call() {
    return _repository.getUnsyncedTransactions();
  }
}

/// Caso de uso: Marcar transacciones como sincronizadas
class MarkTransactionsAsSynced {
  final TransactionRepository _repository;

  MarkTransactionsAsSynced(this._repository);

  Future<Either<Failure, void>> call(List<String> ids) {
    return _repository.markAsSynced(ids);
  }
}
