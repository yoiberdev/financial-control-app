import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/errors/failures.dart';
import '../entities/budget.dart';
import '../repositories/budget_repository.dart';

/// Parámetros para crear un presupuesto
class CreateBudgetParams {
  final String name;
  final double limit;
  final String? categoryId;
  final BudgetPeriod period;

  const CreateBudgetParams({
    required this.name,
    required this.limit,
    this.categoryId,
    this.period = BudgetPeriod.monthly,
  });
}

/// Caso de uso: Crear un nuevo presupuesto
class CreateBudget {
  final BudgetRepository _repository;
  final Uuid _uuid;

  CreateBudget(this._repository, [Uuid? uuid]) : _uuid = uuid ?? const Uuid();

  Future<Either<Failure, Budget>> call(CreateBudgetParams params) {
    if (params.name.trim().isEmpty) {
      return Future.value(
        const Left(Failure.validation(message: 'El nombre es requerido')),
      );
    }

    if (params.limit <= 0) {
      return Future.value(
        const Left(Failure.validation(message: 'El límite debe ser mayor a 0')),
      );
    }

    final now = DateTime.now();
    final budget = Budget(
      id: _uuid.v4(),
      name: params.name.trim(),
      limit: params.limit,
      categoryId: params.categoryId?.trim(),
      period: params.period,
      createdAt: now,
      updatedAt: now,
      isSynced: false,
    );

    return _repository.createBudget(budget);
  }
}
