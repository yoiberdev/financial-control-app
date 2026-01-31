import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

/// Caso de uso: Obtener resumen de transacciones
class GetTransactionSummary {
  final TransactionRepository _repository;

  GetTransactionSummary(this._repository);

  Future<Either<Failure, TransactionSummary>> call({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _repository.getTransactionSummary(
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// Resumen del mes actual
  Future<Either<Failure, TransactionSummary>> currentMonth() {
    final now = DateTime.now();
    return call(
      startDate: DateTime(now.year, now.month, 1),
      endDate: DateTime(now.year, now.month + 1, 0, 23, 59, 59),
    );
  }

  /// Resumen de los últimos N días
  Future<Either<Failure, TransactionSummary>> lastDays(int days) {
    final now = DateTime.now();
    return call(
      startDate: now.subtract(Duration(days: days)),
      endDate: now,
    );
  }
}
