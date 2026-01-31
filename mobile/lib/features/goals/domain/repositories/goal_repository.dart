import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/goal.dart';

/// Interfaz del repositorio de metas de ahorro
abstract class GoalRepository {
  /// Obtiene todas las metas con filtros opcionales
  Future<Either<Failure, List<Goal>>> getGoals({
    GoalFilter filter = GoalFilter.active,
  });

  /// Obtiene una meta por ID
  Future<Either<Failure, Goal>> getGoalById(String id);

  /// Crea una nueva meta
  Future<Either<Failure, Goal>> createGoal(Goal goal);

  /// Actualiza una meta existente
  Future<Either<Failure, Goal>> updateGoal(Goal goal);

  /// Elimina una meta (soft delete)
  Future<Either<Failure, void>> deleteGoal(String id);

  /// Deposita dinero en una meta
  Future<Either<Failure, Goal>> depositToGoal({
    required String goalId,
    required double amount,
    String? note,
  });

  /// Retira dinero de una meta
  Future<Either<Failure, Goal>> withdrawFromGoal({
    required String goalId,
    required double amount,
    String? note,
  });

  /// Obtiene el resumen de todas las metas
  Future<Either<Failure, GoalsSummary>> getGoalsSummary();

  /// Obtiene metas pendientes de sincronización
  Future<Either<Failure, List<Goal>>> getUnsyncedGoals();

  /// Marca metas como sincronizadas
  Future<Either<Failure, void>> markAsSynced(List<String> ids);

  /// Sincroniza metas con el servidor
  Future<Either<Failure, void>> syncGoals();

  /// Stream de metas (para UI reactiva)
  Stream<Either<Failure, List<Goal>>> watchGoals({
    GoalFilter filter = GoalFilter.active,
  });

  /// Stream de una meta específica
  Stream<Either<Failure, Goal>> watchGoal(String id);
}
