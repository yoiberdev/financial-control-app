import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

/// Caso de uso: Obtener lista de transacciones
class GetTransactions {
  final TransactionRepository _repository;

  GetTransactions(this._repository);

  Future<Either<Failure, List<Transaction>>> call({
    TransactionFilter filter = TransactionFilter.empty,
    int? limit,
    int? offset,
  }) {
    return _repository.getTransactions(
      filter: filter,
      limit: limit,
      offset: offset,
    );
  }
}
