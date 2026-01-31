import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/recurring_pattern.dart';
import '../repositories/recurring_pattern_repository.dart';

/// Use case para toggle (activar/desactivar) un patrón recurrente
class ToggleRecurringPattern {
  final RecurringPatternRepository _repository;

  const ToggleRecurringPattern({
    required RecurringPatternRepository repository,
  }) : _repository = repository;

  /// Alterna el estado isActive del patrón
  Future<Either<Failure, RecurringPattern>> call(String patternId) async {
    // Obtener patrón actual
    final result = await _repository.getPatternById(patternId);

    return result.fold(
      (failure) => Left(failure),
      (pattern) async {
        if (pattern == null) {
          return const Left(
            Failure.notFound(message: 'Patrón recurrente no encontrado'),
          );
        }

        // Toggle isActive
        final updated = pattern.copyWith(
          isActive: !pattern.isActive,
          updatedAt: DateTime.now(),
        );

        return _repository.updatePattern(updated);
      },
    );
  }

  /// Establece explícitamente el estado isActive
  Future<Either<Failure, RecurringPattern>> setActive(
    String patternId,
    bool isActive,
  ) async {
    final result = await _repository.getPatternById(patternId);

    return result.fold(
      (failure) => Left(failure),
      (pattern) async {
        if (pattern == null) {
          return const Left(
            Failure.notFound(message: 'Patrón recurrente no encontrado'),
          );
        }

        if (pattern.isActive == isActive) {
          return Right(pattern); // No change needed
        }

        final updated = pattern.copyWith(
          isActive: isActive,
          updatedAt: DateTime.now(),
        );

        return _repository.updatePattern(updated);
      },
    );
  }
}
