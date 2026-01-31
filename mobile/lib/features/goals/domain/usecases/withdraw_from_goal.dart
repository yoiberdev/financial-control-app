import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/goal.dart';
import '../repositories/goal_repository.dart';

/// Parámetros para retirar de una meta
class WithdrawFromGoalParams {
  final String goalId;
  final double amount;
  final String? note;

  const WithdrawFromGoalParams({
    required this.goalId,
    required this.amount,
    this.note,
  });
}

/// Caso de uso: Retirar dinero de una meta
class WithdrawFromGoal {
  final GoalRepository _repository;

  WithdrawFromGoal(this._repository);

  Future<Either<Failure, Goal>> call(WithdrawFromGoalParams params) async {
    // Validaciones de negocio
    if (params.goalId.isEmpty) {
      return const Left(Failure.validation(message: 'ID de meta inválido'));
    }

    if (params.amount <= 0) {
      return const Left(Failure.validation(message: 'El monto debe ser mayor a 0'));
    }

    // Verificar que haya suficiente saldo
    final goalResult = await _repository.getGoalById(params.goalId);

    return goalResult.fold(
      (failure) => Left(failure),
      (goal) {
        if (params.amount > goal.currentAmount) {
          return const Left(Failure.validation(
            message: 'No hay suficiente saldo en la meta',
          ));
        }

        return _repository.withdrawFromGoal(
          goalId: params.goalId,
          amount: params.amount,
          note: params.note,
        );
      },
    );
  }
}
