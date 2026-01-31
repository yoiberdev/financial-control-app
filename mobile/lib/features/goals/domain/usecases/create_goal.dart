import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../entities/goal.dart';
import '../repositories/goal_repository.dart';

/// Parámetros para crear una meta
class CreateGoalParams {
  final String name;
  final String? description;
  final double targetAmount;
  final double initialAmount;
  final DateTime? deadline;
  final String colorHex;
  final String iconName;

  const CreateGoalParams({
    required this.name,
    this.description,
    required this.targetAmount,
    this.initialAmount = 0,
    this.deadline,
    this.colorHex = '#2563EB',
    this.iconName = 'savings',
  });
}

/// Caso de uso: Crear una nueva meta
class CreateGoal {
  final GoalRepository _repository;
  final Uuid _uuid;

  CreateGoal(this._repository, [Uuid? uuid]) : _uuid = uuid ?? const Uuid();

  Future<Either<Failure, Goal>> call(CreateGoalParams params) {
    // Validaciones de negocio
    if (params.name.trim().isEmpty) {
      return Future.value(
        const Left(Failure.validation(message: 'El nombre es requerido')),
      );
    }

    if (params.targetAmount <= 0) {
      return Future.value(
        const Left(Failure.validation(message: 'El monto objetivo debe ser mayor a 0')),
      );
    }

    if (params.initialAmount < 0) {
      return Future.value(
        const Left(Failure.validation(message: 'El monto inicial no puede ser negativo')),
      );
    }

    if (params.initialAmount > params.targetAmount) {
      return Future.value(
        const Left(Failure.validation(
          message: 'El monto inicial no puede ser mayor al objetivo',
        )),
      );
    }

    if (params.deadline != null && params.deadline!.isBefore(DateTime.now())) {
      return Future.value(
        const Left(Failure.validation(
          message: 'La fecha límite debe ser en el futuro',
        )),
      );
    }

    final now = DateTime.now();
    final goal = Goal(
      id: _uuid.v4(),
      name: params.name.trim(),
      description: params.description?.trim(),
      targetAmount: params.targetAmount,
      currentAmount: params.initialAmount,
      deadline: params.deadline,
      colorHex: params.colorHex,
      iconName: params.iconName,
      createdAt: now,
      updatedAt: now,
      isSynced: false,
      isCompleted: params.initialAmount >= params.targetAmount,
    );

    return _repository.createGoal(goal);
  }
}
