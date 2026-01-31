import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_datasource.dart';
import '../datasources/transaction_remote_datasource.dart';
import '../mappers/transaction_mapper.dart';

/// Implementación del repositorio de transacciones
/// Implementa patrón offline-first con sincronización
class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource _localDataSource;
  final TransactionRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;
  final Uuid _uuid;
  bool _isSyncing = false;

  TransactionRepositoryImpl({
    required TransactionLocalDataSource localDataSource,
    required TransactionRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
    Uuid? uuid,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo,
        _uuid = uuid ?? const Uuid();

  @override
  Future<Either<Failure, List<Transaction>>> getTransactions({
    TransactionFilter filter = TransactionFilter.empty,
    int? limit,
    int? offset,
  }) async {
    try {
      // Siempre leer de local primero (offline-first)
      final transactions = await _localDataSource.getTransactions(
        filter: filter,
        limit: limit,
        offset: offset,
      );

      // Intentar sincronizar en background si hay conexión
      _trySyncInBackground();

      return Right(transactions);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, Transaction>> getTransactionById(String id) async {
    try {
      final transaction = await _localDataSource.getTransactionById(id);

      if (transaction == null) {
        return const Left(Failure.notFound(message: 'Transacción no encontrada'));
      }

      return Right(transaction);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, Transaction>> createTransaction(
    Transaction transaction,
  ) async {
    try {
      final now = DateTime.now();
      final newTransaction = transaction.copyWith(
        id: transaction.id.isEmpty ? _uuid.v4() : transaction.id,
        createdAt: now,
        updatedAt: now,
        isSynced: false,
      );

      // Guardar localmente primero
      final saved = await _localDataSource.saveTransaction(newTransaction);

      // Intentar sincronizar si hay conexión
      if (await _networkInfo.isConnected) {
        try {
          final dto = TransactionMapper.toDto(saved);
          final remoteDto = await _remoteDataSource.createTransaction(dto);
          final synced = TransactionMapper.fromDto(remoteDto).copyWith(isSynced: true);
          await _localDataSource.saveTransaction(synced);
          return Right(synced);
        } catch (_) {
          // Si falla la sincronización, retornar el local
          return Right(saved);
        }
      }

      return Right(saved);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, Transaction>> updateTransaction(
    Transaction transaction,
  ) async {
    try {
      final updated = transaction.copyWith(
        updatedAt: DateTime.now(),
        isSynced: false,
      );

      // Guardar localmente
      final saved = await _localDataSource.saveTransaction(updated);

      // Intentar sincronizar si hay conexión
      if (await _networkInfo.isConnected) {
        try {
          final dto = TransactionMapper.toDto(saved);
          final remoteDto = await _remoteDataSource.updateTransaction(dto);
          final synced = TransactionMapper.fromDto(remoteDto).copyWith(isSynced: true);
          await _localDataSource.saveTransaction(synced);
          return Right(synced);
        } catch (_) {
          return Right(saved);
        }
      }

      return Right(saved);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(String id) async {
    try {
      // Obtener la transacción actual
      final current = await _localDataSource.getTransactionById(id);
      if (current == null) {
        return const Left(Failure.notFound(message: 'Transacción no encontrada'));
      }

      // Soft delete: marcar como eliminada
      final deleted = current.markAsDeleted();
      await _localDataSource.saveTransaction(deleted);

      // Intentar sincronizar si hay conexión
      if (await _networkInfo.isConnected) {
        try {
          await _remoteDataSource.deleteTransaction(id);
          // Si se eliminó remotamente, eliminar también localmente
          await _localDataSource.deleteTransaction(id);
        } catch (_) {
          // Si falla, quedará pendiente de sync
        }
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, void>> hardDeleteTransaction(String id) async {
    try {
      await _localDataSource.deleteTransaction(id);

      if (await _networkInfo.isConnected) {
        try {
          await _remoteDataSource.deleteTransaction(id);
        } catch (_) {
          // Ignorar errores remotos en hard delete local
        }
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, TransactionSummary>> getTransactionSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final filter = TransactionFilter(
        startDate: startDate,
        endDate: endDate,
      );

      final transactions = await _localDataSource.getTransactions(filter: filter);
      final summary = TransactionMapper.calculateSummary(transactions);

      return Right(summary);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getUnsyncedTransactions() async {
    try {
      final transactions = await _localDataSource.getUnsyncedTransactions();
      return Right(transactions);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, void>> markAsSynced(List<String> ids) async {
    try {
      await _localDataSource.markAsSynced(ids);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, void>> syncTransactions() async {
    try {
      if (!await _networkInfo.isConnected) {
        return const Left(Failure.network());
      }

      // Obtener transacciones no sincronizadas
      final unsynced = await _localDataSource.getUnsyncedTransactions();
      if (unsynced.isEmpty) return const Right(null);

      // Convertir a DTOs
      final dtos = TransactionMapper.toDtoList(unsynced);

      // Sincronizar con el servidor
      final syncedDtos = await _remoteDataSource.syncTransactions(dtos);

      // Actualizar localmente las sincronizadas
      final synced = syncedDtos.map((dto) =>
        TransactionMapper.fromDto(dto).copyWith(isSynced: true)
      ).toList();

      await _localDataSource.saveTransactions(synced);

      return const Right(null);
    } on NetworkException catch (e) {
      return Left(Failure.network(message: e.message));
    } on ServerException catch (e) {
      return Left(Failure.server(message: e.message, statusCode: e.statusCode));
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Stream<Either<Failure, List<Transaction>>> watchTransactions({
    TransactionFilter filter = TransactionFilter.empty,
  }) {
    return _localDataSource
        .watchTransactions(filter: filter)
        .transform(
          StreamTransformer<List<Transaction>,
              Either<Failure, List<Transaction>>>.fromHandlers(
            handleData: (data, sink) {
              sink.add(Right(data));
            },
            handleError: (error, stackTrace, sink) {
              if (error is CacheException) {
                sink.add(Left(Failure.cache(message: error.message)));
              } else {
                sink.add(Left(
                  Failure.unexpected(message: error.toString(), error: error),
                ));
              }
            },
          ),
        );
  }

  @override
  Future<Either<Failure, Transaction>> stopRecurrence(String id) async {
    try {
      final current = await _localDataSource.getTransactionById(id);
      if (current == null) {
        return const Left(Failure.notFound(message: 'Transacción no encontrada'));
      }

      final updated = current.copyWith(
        isRecurring: false,
        recurrenceFrequency: null,
        recurrenceEndDate: null,
        updatedAt: DateTime.now(),
        isSynced: false,
      );

      final saved = await _localDataSource.saveTransaction(updated);

      if (await _networkInfo.isConnected) {
        try {
          final remoteDto = await _remoteDataSource.stopRecurrence(id);
          final synced = TransactionMapper.fromDto(remoteDto).copyWith(isSynced: true);
          await _localDataSource.saveTransaction(synced);
          return Right(synced);
        } catch (_) {
          return Right(saved);
        }
      }

      return Right(saved);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getActiveRecurringTransactions() async {
    try {
      final filter = const TransactionFilter(isRecurring: true);
      final transactions = await _localDataSource.getTransactions(filter: filter);
      return Right(transactions.where((t) => !t.isDeleted).toList());
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> generatePendingRecurrences() async {
    try {
      final recurringResult = await getActiveRecurringTransactions();

      return recurringResult.fold(
        (failure) => Left(failure),
        (recurringTransactions) async {
          final generated = <Transaction>[];
          final now = DateTime.now();

          for (final transaction in recurringTransactions) {
            if (transaction.recurrenceFrequency == null) continue;

            // Calcular próxima fecha
            final nextDate = _calculateNextDate(
              transaction.date,
              transaction.recurrenceFrequency!,
            );

            // Si ya pasó y no ha alcanzado la fecha de fin
            if (nextDate.isBefore(now)) {
              final endDate = transaction.recurrenceEndDate;
              if (endDate == null || nextDate.isBefore(endDate)) {
                final newTransaction = Transaction(
                  id: _uuid.v4(),
                  type: transaction.type,
                  amount: transaction.amount,
                  description: transaction.description,
                  categoryId: transaction.categoryId,
                  date: nextDate,
                  isRecurring: false,
                  parentTransactionId: transaction.id,
                  notes: transaction.notes,
                  tags: transaction.tags,
                  createdAt: now,
                  updatedAt: now,
                  isSynced: false,
                );

                await _localDataSource.saveTransaction(newTransaction);
                generated.add(newTransaction);
              }
            }
          }

          return Right(generated);
        },
      );
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  /// Calcula la próxima fecha según la frecuencia
  DateTime _calculateNextDate(DateTime lastDate, RecurrenceFrequency frequency) {
    switch (frequency) {
      case RecurrenceFrequency.daily:
        return lastDate.add(const Duration(days: 1));
      case RecurrenceFrequency.weekly:
        return lastDate.add(const Duration(days: 7));
      case RecurrenceFrequency.biweekly:
        return lastDate.add(const Duration(days: 14));
      case RecurrenceFrequency.monthly:
        return DateTime(lastDate.year, lastDate.month + 1, lastDate.day);
      case RecurrenceFrequency.yearly:
        return DateTime(lastDate.year + 1, lastDate.month, lastDate.day);
    }
  }

  /// Intenta sincronizar en background (con protección contra ejecución concurrente)
  void _trySyncInBackground() {
    if (_isSyncing) return;

    Future.microtask(() async {
      if (_isSyncing) return;
      _isSyncing = true;
      try {
        if (await _networkInfo.isConnected) {
          await syncTransactions();
        }
      } finally {
        _isSyncing = false;
      }
    });
  }
}
