import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/goal.dart';
import '../repositories/goal_repository.dart';

/// Caso de uso: Obtener lista de metas
class GetGoals {
  final GoalRepository _repository;

  GetGoals(this._repository);

  Future<Either<Failure, List<Goal>>> call({
    GoalFilter filter = GoalFilter.active,
  }) {
    return _repository.getGoals(filter: filter);
  }
}

/// Caso de uso: Obtener una meta por ID
class GetGoalById {
  final GoalRepository _repository;

  GetGoalById(this._repository);

  Future<Either<Failure, Goal>> call(String id) {
    if (id.isEmpty) {
      return Future.value(
        const Left(Failure.validation(message: 'ID de meta inválido')),
      );
    }
    return _repository.getGoalById(id);
  }
}

/// Caso de uso: Obtener resumen de metas
class GetGoalsSummary {
  final GoalRepository _repository;

  GetGoalsSummary(this._repository);

  Future<Either<Failure, GoalsSummary>> call() {
    return _repository.getGoalsSummary();
  }
}

/// Caso de uso: Observar metas en tiempo real
class WatchGoals {
  final GoalRepository _repository;

  WatchGoals(this._repository);

  Stream<Either<Failure, List<Goal>>> call({
    GoalFilter filter = GoalFilter.active,
  }) {
    return _repository.watchGoals(filter: filter);
  }
}

/// Caso de uso: Observar una meta específica
class WatchGoal {
  final GoalRepository _repository;

  WatchGoal(this._repository);

  Stream<Either<Failure, Goal>> call(String id) {
    return _repository.watchGoal(id);
  }
}
