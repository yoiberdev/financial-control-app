import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

/// Caso de uso: Observar transacciones en tiempo real
class WatchTransactions {
  final TransactionRepository _repository;

  WatchTransactions(this._repository);

  Stream<Either<Failure, List<Transaction>>> call({
    TransactionFilter filter = TransactionFilter.empty,
  }) {
    return _repository.watchTransactions(filter: filter);
  }
}
