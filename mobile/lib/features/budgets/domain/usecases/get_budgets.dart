import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/budget.dart';
import '../repositories/budget_repository.dart';

/// Caso de uso: Obtener lista de presupuestos
class GetBudgets {
  final BudgetRepository _repository;

  GetBudgets(this._repository);

  Future<Either<Failure, List<Budget>>> call({
    BudgetFilter filter = BudgetFilter.active,
  }) {
    return _repository.getBudgets(filter: filter);
  }
}

/// Caso de uso: Obtener un presupuesto por ID
class GetBudgetById {
  final BudgetRepository _repository;

  GetBudgetById(this._repository);

  Future<Either<Failure, Budget>> call(String id) {
    if (id.isEmpty) {
      return Future.value(
        const Left(Failure.validation(message: 'ID de presupuesto inválido')),
      );
    }
    return _repository.getBudgetById(id);
  }
}

/// Caso de uso: Observar presupuestos en tiempo real
class WatchBudgets {
  final BudgetRepository _repository;

  WatchBudgets(this._repository);

  Stream<Either<Failure, List<Budget>>> call({
    BudgetFilter filter = BudgetFilter.active,
  }) {
    return _repository.watchBudgets(filter: filter);
  }
}
