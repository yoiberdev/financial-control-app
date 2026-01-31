import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';

/// Interfaz del repositorio de transacciones
/// Define el contrato que debe cumplir cualquier implementación
abstract class TransactionRepository {
  /// Obtiene todas las transacciones con filtros opcionales
  Future<Either<Failure, List<Transaction>>> getTransactions({
    TransactionFilter filter = TransactionFilter.empty,
    int? limit,
    int? offset,
  });

  /// Obtiene una transacción por ID
  Future<Either<Failure, Transaction>> getTransactionById(String id);

  /// Crea una nueva transacción
  Future<Either<Failure, Transaction>> createTransaction(Transaction transaction);

  /// Actualiza una transacción existente
  Future<Either<Failure, Transaction>> updateTransaction(Transaction transaction);

  /// Elimina una transacción (soft delete)
  Future<Either<Failure, void>> deleteTransaction(String id);

  /// Elimina una transacción permanentemente
  Future<Either<Failure, void>> hardDeleteTransaction(String id);

  /// Obtiene resumen de transacciones para un período
  Future<Either<Failure, TransactionSummary>> getTransactionSummary({
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Obtiene transacciones pendientes de sincronización
  Future<Either<Failure, List<Transaction>>> getUnsyncedTransactions();

  /// Marca transacciones como sincronizadas
  Future<Either<Failure, void>> markAsSynced(List<String> ids);

  /// Sincroniza transacciones con el servidor
  Future<Either<Failure, void>> syncTransactions();

  /// Stream de transacciones (para UI reactiva)
  Stream<Either<Failure, List<Transaction>>> watchTransactions({
    TransactionFilter filter = TransactionFilter.empty,
  });

  /// Detiene la recurrencia de una transacción
  Future<Either<Failure, Transaction>> stopRecurrence(String id);

  /// Obtiene transacciones recurrentes activas
  Future<Either<Failure, List<Transaction>>> getActiveRecurringTransactions();

  /// Genera transacciones pendientes de recurrencias
  Future<Either<Failure, List<Transaction>>> generatePendingRecurrences();
}
