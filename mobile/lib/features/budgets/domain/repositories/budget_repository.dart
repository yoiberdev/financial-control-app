import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/budget.dart';

/// Interfaz del repositorio de presupuestos
abstract class BudgetRepository {
  /// Obtiene todos los presupuestos con filtros opcionales
  Future<Either<Failure, List<Budget>>> getBudgets({
    BudgetFilter filter = BudgetFilter.active,
  });

  /// Obtiene un presupuesto por ID
  Future<Either<Failure, Budget>> getBudgetById(String id);

  /// Crea un nuevo presupuesto
  Future<Either<Failure, Budget>> createBudget(Budget budget);

  /// Actualiza un presupuesto existente
  Future<Either<Failure, Budget>> updateBudget(Budget budget);

  /// Elimina un presupuesto (soft delete)
  Future<Either<Failure, void>> deleteBudget(String id);

  /// Obtiene presupuestos pendientes de sincronización
  Future<Either<Failure, List<Budget>>> getUnsyncedBudgets();

  /// Marca presupuestos como sincronizados
  Future<Either<Failure, void>> markAsSynced(List<String> ids);

  /// Sincroniza presupuestos con el servidor
  Future<Either<Failure, void>> syncBudgets();

  /// Stream de presupuestos (para UI reactiva)
  Stream<Either<Failure, List<Budget>>> watchBudgets({
    BudgetFilter filter = BudgetFilter.active,
  });
}
