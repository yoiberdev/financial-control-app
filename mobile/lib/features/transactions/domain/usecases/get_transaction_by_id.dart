import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

/// Caso de uso: Obtener una transacción por ID
class GetTransactionById {
  final TransactionRepository _repository;

  GetTransactionById(this._repository);

  Future<Either<Failure, Transaction>> call(String id) {
    return _repository.getTransactionById(id);
  }
}
