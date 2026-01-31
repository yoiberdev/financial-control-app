import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/recurring_pattern.dart';

/// Repositorio para patrones recurrentes detectados
/// Solo local (patterns son datos derivados, no necesitan sync remoto)
abstract class RecurringPatternRepository {
  /// Obtiene todos los patrones activos (no dismissed)
  Future<Either<Failure, List<RecurringPattern>>> getPatterns({
    bool includeInactive = false,
    bool includeDismissed = false,
  });

  /// Obtiene un patrón por ID
  Future<Either<Failure, RecurringPattern?>> getPatternById(String id);

  /// Guarda un nuevo patrón
  Future<Either<Failure, RecurringPattern>> savePattern(RecurringPattern pattern);

  /// Guarda múltiples patrones
  Future<Either<Failure, List<RecurringPattern>>> savePatterns(
    List<RecurringPattern> patterns,
  );

  /// Actualiza un patrón existente
  Future<Either<Failure, RecurringPattern>> updatePattern(RecurringPattern pattern);

  /// Elimina un patrón (hard delete)
  Future<Either<Failure, void>> deletePattern(String id);

  /// Stream de patrones (para UI reactiva)
  Stream<Either<Failure, List<RecurringPattern>>> watchPatterns({
    bool includeInactive = false,
    bool includeDismissed = false,
  });
}
