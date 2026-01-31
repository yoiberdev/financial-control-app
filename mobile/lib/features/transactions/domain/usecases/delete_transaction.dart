import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/transaction_repository.dart';

/// Caso de uso: Eliminar una transacción (soft delete)
class DeleteTransaction {
  final TransactionRepository _repository;

  DeleteTransaction(this._repository);

  Future<Either<Failure, void>> call(String id) {
    return _repository.deleteTransaction(id);
  }
}

/// Caso de uso: Eliminar permanentemente una transacción
class HardDeleteTransaction {
  final TransactionRepository _repository;

  HardDeleteTransaction(this._repository);

  Future<Either<Failure, void>> call(String id) {
    return _repository.hardDeleteTransaction(id);
  }
}
