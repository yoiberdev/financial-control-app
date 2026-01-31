import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/goal.dart';
import '../../domain/repositories/goal_repository.dart';
import '../datasources/goal_local_datasource.dart';
import '../datasources/goal_remote_datasource.dart';
import '../models/goal_dto.dart';

/// Implementación del repositorio de metas
/// Implementa patrón offline-first con sincronización
class GoalRepositoryImpl implements GoalRepository {
  final GoalLocalDataSource _localDataSource;
  final GoalRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  GoalRepositoryImpl({
    required GoalLocalDataSource localDataSource,
    required GoalRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<Goal>>> getGoals({
    GoalFilter filter = GoalFilter.active,
  }) async {
    try {
      // Siempre leer de local primero (offline-first)
      final goals = await _localDataSource.getGoals(filter: filter);

      // Intentar sincronizar en background si hay conexión
      _trySyncInBackground();

      return Right(goals);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, Goal>> getGoalById(String id) async {
    try {
      final goal = await _localDataSource.getGoalById(id);

      if (goal == null) {
        return const Left(Failure.notFound(message: 'Meta no encontrada'));
      }

      return Right(goal);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, Goal>> createGoal(Goal goal) async {
    try {
      // Guardar localmente primero
      final saved = await _localDataSource.saveGoal(goal);

      // Intentar sincronizar si hay conexión
      if (await _networkInfo.isConnected) {
        try {
          final dto = GoalDto.fromEntity(saved);
          final remoteDto = await _remoteDataSource.createGoal(dto);
          final synced = remoteDto.toEntity();
          await _localDataSource.saveGoal(synced);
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
  Future<Either<Failure, Goal>> updateGoal(Goal goal) async {
    try {
      final updated = goal.copyWith(
        updatedAt: DateTime.now(),
        isSynced: false,
      );

      // Guardar localmente
      final saved = await _localDataSource.saveGoal(updated);

      // Intentar sincronizar si hay conexión
      if (await _networkInfo.isConnected) {
        try {
          final dto = GoalDto.fromEntity(saved);
          final remoteDto = await _remoteDataSource.updateGoal(dto);
          final synced = remoteDto.toEntity();
          await _localDataSource.saveGoal(synced);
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
  Future<Either<Failure, void>> deleteGoal(String id) async {
    try {
      // Soft delete localmente
      await _localDataSource.deleteGoal(id);

      // Intentar sincronizar si hay conexión
      if (await _networkInfo.isConnected) {
        try {
          await _remoteDataSource.deleteGoal(id);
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
  Future<Either<Failure, Goal>> depositToGoal({
    required String goalId,
    required double amount,
    String? note,
  }) async {
    try {
      // Obtener la meta actual
      final current = await _localDataSource.getGoalById(goalId);
      if (current == null) {
        return const Left(Failure.notFound(message: 'Meta no encontrada'));
      }

      // Realizar el depósito
      final updated = current.deposit(amount, note: note);
      await _localDataSource.saveGoal(updated);

      // Intentar sincronizar si hay conexión
      if (await _networkInfo.isConnected) {
        try {
          final remoteDto = await _remoteDataSource.depositToGoal(goalId, amount, note);
          final synced = remoteDto.toEntity();
          await _localDataSource.saveGoal(synced);
          return Right(synced);
        } catch (_) {
          return Right(updated);
        }
      }

      return Right(updated);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, Goal>> withdrawFromGoal({
    required String goalId,
    required double amount,
    String? note,
  }) async {
    try {
      // Obtener la meta actual
      final current = await _localDataSource.getGoalById(goalId);
      if (current == null) {
        return const Left(Failure.notFound(message: 'Meta no encontrada'));
      }

      // Verificar saldo
      if (amount > current.currentAmount) {
        return const Left(Failure.validation(
          message: 'No hay suficiente saldo en la meta',
        ));
      }

      // Realizar el retiro
      final updated = current.withdraw(amount, note: note);
      await _localDataSource.saveGoal(updated);

      // Intentar sincronizar si hay conexión
      if (await _networkInfo.isConnected) {
        try {
          final remoteDto = await _remoteDataSource.withdrawFromGoal(goalId, amount, note);
          final synced = remoteDto.toEntity();
          await _localDataSource.saveGoal(synced);
          return Right(synced);
        } catch (_) {
          return Right(updated);
        }
      }

      return Right(updated);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, GoalsSummary>> getGoalsSummary() async {
    try {
      final goalsResult = await getGoals(filter: GoalFilter.all);

      return goalsResult.fold(
        (failure) => Left(failure),
        (goals) => Right(GoalsSummary.fromGoals(goals)),
      );
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString(), error: e));
    }
  }

  @override
  Future<Either<Failure, List<Goal>>> getUnsyncedGoals() async {
    try {
      final goals = await _localDataSource.getUnsyncedGoals();
      return Right(goals);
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
  Future<Either<Failure, void>> syncGoals() async {
    try {
      if (!await _networkInfo.isConnected) {
        return const Left(Failure.network());
      }

      // Obtener metas no sincronizadas
      final unsynced = await _localDataSource.getUnsyncedGoals();
      if (unsynced.isEmpty) return const Right(null);

      // Convertir a DTOs
      final dtos = unsynced.map((g) => GoalDto.fromEntity(g)).toList();

      // Sincronizar con el servidor
      final syncedDtos = await _remoteDataSource.syncGoals(dtos);

      // Actualizar localmente las sincronizadas
      final synced = syncedDtos.map((dto) => dto.toEntity()).toList();
      await _localDataSource.saveGoals(synced);

      // Marcar como sincronizadas
      await _localDataSource.markAsSynced(synced.map((g) => g.id).toList());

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
  Stream<Either<Failure, List<Goal>>> watchGoals({
    GoalFilter filter = GoalFilter.active,
  }) {
    return _localDataSource
        .watchGoals(filter: filter)
        .map((goals) => Right<Failure, List<Goal>>(goals))
        .handleError((error) {
      if (error is CacheException) {
        return Left<Failure, List<Goal>>(Failure.cache(message: error.message));
      }
      return Left<Failure, List<Goal>>(
        Failure.unexpected(message: error.toString(), error: error),
      );
    });
  }

  @override
  Stream<Either<Failure, Goal>> watchGoal(String id) {
    return _localDataSource.watchGoal(id).map((goal) {
      if (goal == null) {
        return const Left<Failure, Goal>(
          Failure.notFound(message: 'Meta no encontrada'),
        );
      }
      return Right<Failure, Goal>(goal);
    }).handleError((error) {
      if (error is CacheException) {
        return Left<Failure, Goal>(Failure.cache(message: error.message));
      }
      return Left<Failure, Goal>(
        Failure.unexpected(message: error.toString(), error: error),
      );
    });
  }

  /// Intenta sincronizar en background
  void _trySyncInBackground() {
    Future.microtask(() async {
      if (await _networkInfo.isConnected) {
        await syncGoals();
      }
    });
  }
}
