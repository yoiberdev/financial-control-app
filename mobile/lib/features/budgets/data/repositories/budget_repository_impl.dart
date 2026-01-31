import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart' as domain;
import '../datasources/budget_local_datasource.dart';
import '../datasources/budget_remote_datasource.dart';
import '../models/budget_dto.dart';

/// Implementación del repositorio de presupuestos
/// Implementa patrón offline-first con sincronización
class BudgetRepositoryImpl implements domain.BudgetRepository {
  final BudgetLocalDataSource _localDataSource;
  final BudgetRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  BudgetRepositoryImpl({
    required BudgetLocalDataSource localDataSource,
    required BudgetRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<Budget>>> getBudgets({
    BudgetFilter filter = BudgetFilter.active,
  }) async {
    try {
      final budgets = await _localDataSource.getBudgets(filter: filter);
      _trySyncInBackground();
      return Right(budgets);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, Budget>> getBudgetById(String id) async {
    try {
      final budget = await _localDataSource.getBudgetById(id);
      if (budget == null) {
        return const Left(Failure.notFound(message: 'Presupuesto no encontrado'));
      }
      return Right(budget);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, Budget>> createBudget(Budget budget) async {
    try {
      final saved = await _localDataSource.saveBudget(budget);

      if (await _networkInfo.isConnected) {
        try {
          final dto = BudgetDto.fromEntity(saved);
          final remoteDto = await _remoteDataSource.createBudget(dto);
          final synced = remoteDto.toEntity();
          await _localDataSource.saveBudget(synced);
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
  Future<Either<Failure, Budget>> updateBudget(Budget budget) async {
    try {
      final updated = budget.copyWith(
        updatedAt: DateTime.now(),
        isSynced: false,
      );

      final saved = await _localDataSource.saveBudget(updated);

      if (await _networkInfo.isConnected) {
        try {
          final dto = BudgetDto.fromEntity(saved);
          final remoteDto = await _remoteDataSource.updateBudget(dto);
          final synced = remoteDto.toEntity();
          await _localDataSource.saveBudget(synced);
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
  Future<Either<Failure, void>> deleteBudget(String id) async {
    try {
      await _localDataSource.deleteBudget(id);

      if (await _networkInfo.isConnected) {
        try {
          await _remoteDataSource.deleteBudget(id);
          await _localDataSource.markAsSynced([id]);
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
  Future<Either<Failure, List<Budget>>> getUnsyncedBudgets() async {
    try {
      final budgets = await _localDataSource.getUnsyncedBudgets();
      return Right(budgets);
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
  Future<Either<Failure, void>> syncBudgets() async {
    try {
      if (!await _networkInfo.isConnected) {
        return const Left(Failure.network());
      }

      final unsynced = await _localDataSource.getUnsyncedBudgets();
      if (unsynced.isEmpty) return const Right(null);

      final dtos = unsynced.map((b) => BudgetDto.fromEntity(b)).toList();
      final syncedDtos = await _remoteDataSource.syncBudgets(dtos);

      final synced = syncedDtos.map((dto) => dto.toEntity()).toList();
      await _localDataSource.saveBudgets(synced);
      await _localDataSource.markAsSynced(synced.map((b) => b.id).toList());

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
  Stream<Either<Failure, List<Budget>>> watchBudgets({
    BudgetFilter filter = BudgetFilter.active,
  }) {
    return _localDataSource
        .watchBudgets(filter: filter)
        .map((budgets) => Right<Failure, List<Budget>>(budgets))
        .handleError((error) {
      if (error is CacheException) {
        return Left<Failure, List<Budget>>(Failure.cache(message: error.message));
      }
      return Left<Failure, List<Budget>>(
        Failure.unexpected(message: error.toString(), error: error),
      );
    });
  }

  void _trySyncInBackground() {
    Future.microtask(() async {
      if (await _networkInfo.isConnected) {
        await syncBudgets();
      }
    });
  }
}
