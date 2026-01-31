import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/hive/hive_boxes.dart';
import '../../domain/entities/budget.dart';
import '../models/budget_hive_model.dart';

/// Data source local para presupuestos (Hive)
abstract class BudgetLocalDataSource {
  Future<List<Budget>> getBudgets({BudgetFilter filter = BudgetFilter.active});
  Future<Budget?> getBudgetById(String id);
  Future<Budget> saveBudget(Budget budget);
  Future<void> saveBudgets(List<Budget> budgets);
  Future<void> deleteBudget(String id);
  Future<List<Budget>> getUnsyncedBudgets();
  Future<void> markAsSynced(List<String> ids);
  Stream<List<Budget>> watchBudgets({BudgetFilter filter = BudgetFilter.active});
}

/// Implementación de BudgetLocalDataSource usando Hive
class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  static const _boxName = HiveBoxes.budgets;
  Box<Map>? _box;

  Future<Box<Map>> get box async {
    _box ??= await Hive.openBox<Map>(_boxName);
    return _box!;
  }

  @override
  Future<List<Budget>> getBudgets({BudgetFilter filter = BudgetFilter.active}) async {
    try {
      final b = await box;
      final budgets = <Budget>[];

      for (final key in b.keys) {
        final data = b.get(key);
        if (data != null) {
          final model = BudgetHiveModel.fromMap(Map<String, dynamic>.from(data));
          final budget = model.toEntity();

          if (!filter.includeDeleted && budget.isDeleted) continue;
          if (filter.period != null && budget.period != filter.period) continue;

          budgets.add(budget);
        }
      }

      budgets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return budgets;
    } catch (e) {
      throw CacheException('Error al obtener presupuestos: $e');
    }
  }

  @override
  Future<Budget?> getBudgetById(String id) async {
    try {
      final b = await box;
      final data = b.get(id);
      if (data == null) return null;

      final model = BudgetHiveModel.fromMap(Map<String, dynamic>.from(data));
      return model.toEntity();
    } catch (e) {
      throw CacheException('Error al obtener presupuesto: $e');
    }
  }

  @override
  Future<Budget> saveBudget(Budget budget) async {
    try {
      final b = await box;
      final model = BudgetHiveModel.fromEntity(budget);
      await b.put(budget.id, model.toMap());
      return budget;
    } catch (e) {
      throw CacheException('Error al guardar presupuesto: $e');
    }
  }

  @override
  Future<void> saveBudgets(List<Budget> budgets) async {
    try {
      final b = await box;
      final map = <String, Map<String, dynamic>>{};
      for (final budget in budgets) {
        final model = BudgetHiveModel.fromEntity(budget);
        map[budget.id] = model.toMap();
      }
      await b.putAll(map);
    } catch (e) {
      throw CacheException('Error al guardar presupuestos: $e');
    }
  }

  @override
  Future<void> deleteBudget(String id) async {
    try {
      final b = await box;
      final data = b.get(id);
      if (data != null) {
        final model = BudgetHiveModel.fromMap(Map<String, dynamic>.from(data));
        final deleted = model.copyWith(
          isDeleted: true,
          isSynced: false,
          updatedAt: DateTime.now(),
        );
        await b.put(id, deleted.toMap());
      }
    } catch (e) {
      throw CacheException('Error al eliminar presupuesto: $e');
    }
  }

  @override
  Future<List<Budget>> getUnsyncedBudgets() async {
    try {
      final b = await box;
      final budgets = <Budget>[];

      for (final key in b.keys) {
        final data = b.get(key);
        if (data != null) {
          final model = BudgetHiveModel.fromMap(Map<String, dynamic>.from(data));
          if (!model.isSynced) {
            budgets.add(model.toEntity());
          }
        }
      }

      return budgets;
    } catch (e) {
      throw CacheException('Error al obtener presupuestos no sincronizados: $e');
    }
  }

  @override
  Future<void> markAsSynced(List<String> ids) async {
    try {
      final b = await box;
      for (final id in ids) {
        final data = b.get(id);
        if (data != null) {
          final model = BudgetHiveModel.fromMap(Map<String, dynamic>.from(data));

          if (model.isDeleted) {
            await b.delete(id);
          } else {
            final synced = model.copyWith(isSynced: true);
            await b.put(id, synced.toMap());
          }
        }
      }
    } catch (e) {
      throw CacheException('Error al marcar como sincronizado: $e');
    }
  }

  @override
  Stream<List<Budget>> watchBudgets({BudgetFilter filter = BudgetFilter.active}) {
    return Stream.periodic(const Duration(milliseconds: 500))
        .asyncMap((_) => getBudgets(filter: filter));
  }
}
