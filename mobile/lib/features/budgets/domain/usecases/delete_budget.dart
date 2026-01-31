import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/budget_repository.dart';

/// Caso de uso: Eliminar un presupuesto
class DeleteBudget {
  final BudgetRepository _repository;

  DeleteBudget(this._repository);

  Future<Either<Failure, void>> call(String id) {
    if (id.isEmpty) {
      return Future.value(
        const Left(Failure.validation(message: 'ID de presupuesto inválido')),
      );
    }

    return _repository.deleteBudget(id);
  }
}
