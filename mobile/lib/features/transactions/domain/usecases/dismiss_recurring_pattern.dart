import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/recurring_pattern.dart';
import '../repositories/recurring_pattern_repository.dart';

/// Use case para descartar (dismiss) un patrón recurrente
/// El patrón permanece en storage pero no se muestra en UI
class DismissRecurringPattern {
  final RecurringPatternRepository _repository;

  const DismissRecurringPattern({
    required RecurringPatternRepository repository,
  }) : _repository = repository;

  /// Marca el patrón como dismissed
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

        // Marcar como dismissed
        final updated = pattern.copyWith(
          isDismissed: true,
          isActive: false, // También desactivar
          updatedAt: DateTime.now(),
        );

        return _repository.updatePattern(updated);
      },
    );
  }

  /// Restaura un patrón previamente descartado
  Future<Either<Failure, RecurringPattern>> restore(String patternId) async {
    final result = await _repository.getPatternById(patternId);

    return result.fold(
      (failure) => Left(failure),
      (pattern) async {
        if (pattern == null) {
          return const Left(
            Failure.notFound(message: 'Patrón recurrente no encontrado'),
          );
        }

        final updated = pattern.copyWith(
          isDismissed: false,
          isActive: true, // Reactivar
          updatedAt: DateTime.now(),
        );

        return _repository.updatePattern(updated);
      },
    );
  }
}
