import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/storage/hive/hive_boxes.dart';
import '../../domain/entities/category.dart';
import '../models/category_models.dart';

/// Data source local para categorías usando Hive
abstract class CategoryLocalDataSource {
  /// Obtiene todas las categorías
  Future<List<Category>> getCategories({
    CategoryType? type,
    bool includeInactive = false,
  });

  /// Obtiene una categoría por ID
  Future<Category?> getCategoryById(String id);

  /// Obtiene una categoría por nombre
  Future<Category?> getCategoryByName(String name);

  /// Guarda una categoría
  Future<Category> saveCategory(Category category);

  /// Guarda múltiples categorías
  Future<List<Category>> saveCategories(List<Category> categories);

  /// Elimina una categoría
  Future<void> deleteCategory(String id);

  /// Obtiene categorías no sincronizadas
  Future<List<Category>> getUnsyncedCategories();

  /// Marca categorías como sincronizadas
  Future<void> markAsSynced(List<String> ids);

  /// Stream de cambios en categorías
  Stream<List<Category>> watchCategories({CategoryType? type});

  /// Limpia todas las categorías
  Future<void> clear();
}

/// Implementación de CategoryLocalDataSource usando Hive
class CategoryLocalDataSourceImpl implements CategoryLocalDataSource {
  static const _boxName = HiveBoxes.categories;

  Future<Box<dynamic>> _getBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox(_boxName);
    }
    return Hive.box(_boxName);
  }

  @override
  Future<List<Category>> getCategories({
    CategoryType? type,
    bool includeInactive = false,
  }) async {
    try {
      final box = await _getBox();
      final categories = <Category>[];

      for (final key in box.keys) {
        final data = box.get(key);
        if (data != null) {
          final model = CategoryHiveModel.fromMap(Map<String, dynamic>.from(data));
          final entity = model.toEntity();

          // Filtrar por tipo
          if (type != null && entity.type != type) continue;

          // Filtrar inactivas
          if (!includeInactive && !entity.isActive) continue;

          categories.add(entity);
        }
      }

      // Ordenar por nombre
      categories.sort((a, b) => a.name.compareTo(b.name));
      return categories;
    } catch (e) {
      return [];
    }
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    try {
      final box = await _getBox();
      final data = box.get(id);
      if (data == null) return null;

      final model = CategoryHiveModel.fromMap(Map<String, dynamic>.from(data));
      return model.toEntity();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Category?> getCategoryByName(String name) async {
    try {
      final categories = await getCategories(includeInactive: true);
      return categories.firstWhere(
        (c) => c.name.toLowerCase() == name.toLowerCase(),
        orElse: () => throw StateError('Not found'),
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Category> saveCategory(Category category) async {
    final box = await _getBox();
    final model = CategoryHiveModel.fromEntity(category);
    await box.put(category.id, model.toMap());
    return category;
  }

  @override
  Future<List<Category>> saveCategories(List<Category> categories) async {
    final box = await _getBox();
    final entries = <String, Map<String, dynamic>>{};

    for (final category in categories) {
      final model = CategoryHiveModel.fromEntity(category, isSynced: true);
      entries[category.id] = model.toMap();
    }

    await box.putAll(entries);
    return categories;
  }

  @override
  Future<void> deleteCategory(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }

  @override
  Future<List<Category>> getUnsyncedCategories() async {
    try {
      final box = await _getBox();
      final categories = <Category>[];

      for (final key in box.keys) {
        final data = box.get(key);
        if (data != null) {
          final model = CategoryHiveModel.fromMap(Map<String, dynamic>.from(data));
          if (!model.isSynced) {
            categories.add(model.toEntity());
          }
        }
      }

      return categories;
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> markAsSynced(List<String> ids) async {
    final box = await _getBox();

    for (final id in ids) {
      final data = box.get(id);
      if (data != null) {
        final model = CategoryHiveModel.fromMap(Map<String, dynamic>.from(data));
        final synced = model.copyWith(isSynced: true);
        await box.put(id, synced.toMap());
      }
    }
  }

  @override
  Stream<List<Category>> watchCategories({CategoryType? type}) async* {
    final box = await _getBox();

    // Emitir estado inicial
    yield await getCategories(type: type);

    // Escuchar cambios
    await for (final _ in box.watch()) {
      yield await getCategories(type: type);
    }
  }

  @override
  Future<void> clear() async {
    final box = await _getBox();
    await box.clear();
  }
}
