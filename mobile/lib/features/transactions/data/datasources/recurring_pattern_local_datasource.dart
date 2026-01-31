import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/hive/hive_boxes.dart';
import '../../domain/entities/recurring_pattern.dart';
import '../models/recurring_pattern_hive_model.dart';

/// Data source local para patrones recurrentes (Hive)
abstract class RecurringPatternLocalDataSource {
  /// Obtiene patrones con filtros opcionales
  Future<List<RecurringPattern>> getPatterns({
    bool includeInactive = false,
    bool includeDismissed = false,
  });

  /// Obtiene un patrón por ID
  Future<RecurringPattern?> getPatternById(String id);

  /// Guarda un nuevo patrón
  Future<RecurringPattern> savePattern(RecurringPattern pattern);

  /// Guarda múltiples patrones
  Future<List<RecurringPattern>> savePatterns(List<RecurringPattern> patterns);

  /// Actualiza un patrón
  Future<RecurringPattern> updatePattern(RecurringPattern pattern);

  /// Elimina un patrón (hard delete)
  Future<void> deletePattern(String id);

  /// Stream de patrones (polling cada 500ms)
  Stream<List<RecurringPattern>> watchPatterns({
    bool includeInactive = false,
    bool includeDismissed = false,
  });
}

/// Implementación de RecurringPatternLocalDataSource usando Hive
class RecurringPatternLocalDataSourceImpl
    implements RecurringPatternLocalDataSource {
  static const _boxName = HiveBoxes.recurringPatterns;
  Box<Map>? _box;

  Future<Box<Map>> get box async {
    _box ??= await Hive.openBox<Map>(_boxName);
    return _box!;
  }

  @override
  Future<List<RecurringPattern>> getPatterns({
    bool includeInactive = false,
    bool includeDismissed = false,
  }) async {
    try {
      final b = await box;
      final patterns = <RecurringPattern>[];

      for (final key in b.keys) {
        final data = b.get(key);
        if (data != null) {
          final model =
              RecurringPatternHiveModel.fromMap(Map<String, dynamic>.from(data));
          final pattern = model.toEntity();

          // Filtrar según parámetros
          if (!includeDismissed && pattern.isDismissed) continue;
          if (!includeInactive && !pattern.isActive) continue;

          patterns.add(pattern);
        }
      }

      // Ordenar por próxima fecha estimada (más cercana primero)
      patterns.sort((a, b) => a.nextEstimatedDate.compareTo(b.nextEstimatedDate));
      return patterns;
    } catch (e) {
      throw CacheException('Error al obtener patrones recurrentes: $e');
    }
  }

  @override
  Future<RecurringPattern?> getPatternById(String id) async {
    try {
      final b = await box;
      final data = b.get(id);
      if (data == null) return null;

      final model =
          RecurringPatternHiveModel.fromMap(Map<String, dynamic>.from(data));
      return model.toEntity();
    } catch (e) {
      throw CacheException('Error al obtener patrón recurrente: $e');
    }
  }

  @override
  Future<RecurringPattern> savePattern(RecurringPattern pattern) async {
    try {
      final b = await box;
      final model = RecurringPatternHiveModel.fromEntity(pattern);
      await b.put(pattern.id, model.toMap());
      return pattern;
    } catch (e) {
      throw CacheException('Error al guardar patrón recurrente: $e');
    }
  }

  @override
  Future<List<RecurringPattern>> savePatterns(
      List<RecurringPattern> patterns) async {
    try {
      final b = await box;
      final map = <String, Map<String, dynamic>>{};
      for (final pattern in patterns) {
        final model = RecurringPatternHiveModel.fromEntity(pattern);
        map[pattern.id] = model.toMap();
      }
      await b.putAll(map);
      return patterns;
    } catch (e) {
      throw CacheException('Error al guardar patrones recurrentes: $e');
    }
  }

  @override
  Future<RecurringPattern> updatePattern(RecurringPattern pattern) async {
    try {
      final b = await box;
      final model = RecurringPatternHiveModel.fromEntity(
        pattern.copyWith(updatedAt: DateTime.now()),
      );
      await b.put(pattern.id, model.toMap());
      return model.toEntity();
    } catch (e) {
      throw CacheException('Error al actualizar patrón recurrente: $e');
    }
  }

  @override
  Future<void> deletePattern(String id) async {
    try {
      final b = await box;
      await b.delete(id);
    } catch (e) {
      throw CacheException('Error al eliminar patrón recurrente: $e');
    }
  }

  @override
  Stream<List<RecurringPattern>> watchPatterns({
    bool includeInactive = false,
    bool includeDismissed = false,
  }) {
    // Polling cada 500ms para simular stream reactivo
    return Stream.periodic(const Duration(milliseconds: 500))
        .asyncMap((_) => getPatterns(
              includeInactive: includeInactive,
              includeDismissed: includeDismissed,
            ));
  }
}
