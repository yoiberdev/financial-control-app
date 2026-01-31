import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/goal.dart';
import '../repositories/goal_repository.dart';

/// Parámetros para depositar a una meta
class DepositToGoalParams {
  final String goalId;
  final double amount;
  final String? note;

  const DepositToGoalParams({
    required this.goalId,
    required this.amount,
    this.note,
  });
}

/// Caso de uso: Depositar dinero en una meta
class DepositToGoal {
  final GoalRepository _repository;

  DepositToGoal(this._repository);

  Future<Either<Failure, Goal>> call(DepositToGoalParams params) {
    // Validaciones de negocio
    if (params.goalId.isEmpty) {
      return Future.value(
        const Left(Failure.validation(message: 'ID de meta inválido')),
      );
    }

    if (params.amount <= 0) {
      return Future.value(
        const Left(Failure.validation(message: 'El monto debe ser mayor a 0')),
      );
    }

    return _repository.depositToGoal(
      goalId: params.goalId,
      amount: params.amount,
      note: params.note,
    );
  }
}
