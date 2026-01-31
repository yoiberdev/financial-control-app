import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/hive/hive_boxes.dart';
import '../../domain/entities/goal.dart';
import '../models/goal_hive_model.dart';

/// Data source local para metas (Hive)
abstract class GoalLocalDataSource {
  /// Obtiene todas las metas
  Future<List<Goal>> getGoals({GoalFilter filter = GoalFilter.active});

  /// Obtiene una meta por ID
  Future<Goal?> getGoalById(String id);

  /// Guarda una meta
  Future<Goal> saveGoal(Goal goal);

  /// Guarda múltiples metas
  Future<void> saveGoals(List<Goal> goals);

  /// Elimina una meta
  Future<void> deleteGoal(String id);

  /// Obtiene metas no sincronizadas
  Future<List<Goal>> getUnsyncedGoals();

  /// Marca metas como sincronizadas
  Future<void> markAsSynced(List<String> ids);

  /// Stream de metas
  Stream<List<Goal>> watchGoals({GoalFilter filter = GoalFilter.active});

  /// Stream de una meta
  Stream<Goal?> watchGoal(String id);
}

/// Implementación de GoalLocalDataSource usando Hive
class GoalLocalDataSourceImpl implements GoalLocalDataSource {
  static const _boxName = HiveBoxes.goals;
  Box<Map>? _box;

  Future<Box<Map>> get box async {
    _box ??= await Hive.openBox<Map>(_boxName);
    return _box!;
  }

  @override
  Future<List<Goal>> getGoals({GoalFilter filter = GoalFilter.active}) async {
    try {
      final b = await box;
      final goals = <Goal>[];

      for (final key in b.keys) {
        final data = b.get(key);
        if (data != null) {
          final model = GoalHiveModel.fromMap(Map<String, dynamic>.from(data));
          final goal = model.toEntity();

          // Aplicar filtros
          if (!filter.includeDeleted && goal.isDeleted) continue;
          if (!filter.includeCompleted && goal.isCompleted) continue;
          if (filter.status != null && goal.status != filter.status) continue;

          goals.add(goal);
        }
      }

      // Ordenar por fecha de creación descendente
      goals.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return goals;
    } catch (e) {
      throw CacheException('Error al obtener metas: $e');
    }
  }

  @override
  Future<Goal?> getGoalById(String id) async {
    try {
      final b = await box;
      final data = b.get(id);
      if (data == null) return null;

      final model = GoalHiveModel.fromMap(Map<String, dynamic>.from(data));
      return model.toEntity();
    } catch (e) {
      throw CacheException( 'Error al obtener meta: $e');
    }
  }

  @override
  Future<Goal> saveGoal(Goal goal) async {
    try {
      final b = await box;
      final model = GoalHiveModel.fromEntity(goal);
      await b.put(goal.id, model.toMap());
      return goal;
    } catch (e) {
      throw CacheException( 'Error al guardar meta: $e');
    }
  }

  @override
  Future<void> saveGoals(List<Goal> goals) async {
    try {
      final b = await box;
      final map = <String, Map<String, dynamic>>{};
      for (final goal in goals) {
        final model = GoalHiveModel.fromEntity(goal);
        map[goal.id] = model.toMap();
      }
      await b.putAll(map);
    } catch (e) {
      throw CacheException( 'Error al guardar metas: $e');
    }
  }

  @override
  Future<void> deleteGoal(String id) async {
    try {
      final b = await box;
      final data = b.get(id);
      if (data != null) {
        // Soft delete
        final model = GoalHiveModel.fromMap(Map<String, dynamic>.from(data));
        final deleted = model.copyWith(
          isDeleted: true,
          isSynced: false,
          updatedAt: DateTime.now(),
        );
        await b.put(id, deleted.toMap());
      }
    } catch (e) {
      throw CacheException( 'Error al eliminar meta: $e');
    }
  }

  @override
  Future<List<Goal>> getUnsyncedGoals() async {
    try {
      final b = await box;
      final goals = <Goal>[];

      for (final key in b.keys) {
        final data = b.get(key);
        if (data != null) {
          final model = GoalHiveModel.fromMap(Map<String, dynamic>.from(data));
          if (!model.isSynced) {
            goals.add(model.toEntity());
          }
        }
      }

      return goals;
    } catch (e) {
      throw CacheException( 'Error al obtener metas no sincronizadas: $e');
    }
  }

  @override
  Future<void> markAsSynced(List<String> ids) async {
    try {
      final b = await box;
      for (final id in ids) {
        final data = b.get(id);
        if (data != null) {
          final model = GoalHiveModel.fromMap(Map<String, dynamic>.from(data));

          if (model.isDeleted) {
            // Si está eliminada y sincronizada, borrar permanentemente
            await b.delete(id);
          } else {
            final synced = model.copyWith(isSynced: true);
            await b.put(id, synced.toMap());
          }
        }
      }
    } catch (e) {
      throw CacheException( 'Error al marcar como sincronizado: $e');
    }
  }

  @override
  Stream<List<Goal>> watchGoals({GoalFilter filter = GoalFilter.active}) {
    return Stream.periodic(const Duration(milliseconds: 500))
        .asyncMap((_) => getGoals(filter: filter));
  }

  @override
  Stream<Goal?> watchGoal(String id) {
    return Stream.periodic(const Duration(milliseconds: 500))
        .asyncMap((_) => getGoalById(id));
  }
}
