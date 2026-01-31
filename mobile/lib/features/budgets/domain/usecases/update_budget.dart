import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/errors/failures.dart';
import '../entities/budget.dart';
import '../repositories/budget_repository.dart';

/// Parámetros para actualizar un presupuesto
class UpdateBudgetParams {
  final String id;
  final String? name;
  final double? limit;
  final String? categoryId;
  final BudgetPeriod? period;

  const UpdateBudgetParams({
    required this.id,
    this.name,
    this.limit,
    this.categoryId,
    this.period,
  });
}

/// Caso de uso: Actualizar un presupuesto existente
class UpdateBudget {
  final BudgetRepository _repository;

  UpdateBudget(this._repository);

  Future<Either<Failure, Budget>> call(UpdateBudgetParams params) async {
    if (params.id.isEmpty) {
      return const Left(Failure.validation(message: 'ID de presupuesto inválido'));
    }

    if (params.name != null && params.name!.trim().isEmpty) {
      return const Left(Failure.validation(message: 'El nombre no puede estar vacío'));
    }

    if (params.limit != null && params.limit! <= 0) {
      return const Left(Failure.validation(message: 'El límite debe ser mayor a 0'));
    }

    // Obtener presupuesto actual
    final currentResult = await _repository.getBudgetById(params.id);

    return currentResult.fold(
      (failure) => Left(failure),
      (current) {
        final updated = current.copyWith(
          name: params.name?.trim(),
          limit: params.limit,
          categoryId: params.categoryId,
          period: params.period,
          updatedAt: DateTime.now(),
          isSynced: false,
        );

        return _repository.updateBudget(updated);
      },
    );
  }
}
