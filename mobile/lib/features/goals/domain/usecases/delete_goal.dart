import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/goal_repository.dart';

/// Caso de uso: Eliminar una meta
class DeleteGoal {
  final GoalRepository _repository;

  DeleteGoal(this._repository);

  Future<Either<Failure, void>> call(String id) {
    if (id.isEmpty) {
      return Future.value(
        const Left(Failure.validation(message: 'ID de meta inválido')),
      );
    }

    return _repository.deleteGoal(id);
  }
}
