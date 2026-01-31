import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/providers/providers.dart';
import '../../data/datasources/category_local_datasource.dart';
import '../../data/datasources/category_remote_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/usecases/category_usecases.dart';

// ═══════════════════════════════════════════════════════════════════
// Data Sources
// ═══════════════════════════════════════════════════════════════════

/// Provider para el data source local de categorías
final categoryLocalDataSourceProvider = Provider<CategoryLocalDataSource>((ref) {
  return CategoryLocalDataSourceImpl();
});

/// Provider para el data source remoto de categorías
final categoryRemoteDataSourceProvider = Provider<CategoryRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return CategoryRemoteDataSourceImpl(dio);
});

// ═══════════════════════════════════════════════════════════════════
// Repository
// ═══════════════════════════════════════════════════════════════════

/// Provider para el repositorio de categorías
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepositoryImpl(
    localDataSource: ref.watch(categoryLocalDataSourceProvider),
    remoteDataSource: ref.watch(categoryRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

// ═══════════════════════════════════════════════════════════════════
// Use Cases
// ═══════════════════════════════════════════════════════════════════

final getCategoriesUseCaseProvider = Provider<GetCategories>((ref) {
  return GetCategories(ref.watch(categoryRepositoryProvider));
});

final getCategoryByIdUseCaseProvider = Provider<GetCategoryById>((ref) {
  return GetCategoryById(ref.watch(categoryRepositoryProvider));
});

final createCategoryUseCaseProvider = Provider<CreateCategory>((ref) {
  return CreateCategory(ref.watch(categoryRepositoryProvider));
});

final updateCategoryUseCaseProvider = Provider<UpdateCategory>((ref) {
  return UpdateCategory(ref.watch(categoryRepositoryProvider));
});

final deleteCategoryUseCaseProvider = Provider<DeleteCategory>((ref) {
  return DeleteCategory(ref.watch(categoryRepositoryProvider));
});

final watchCategoriesUseCaseProvider = Provider<WatchCategories>((ref) {
  return WatchCategories(ref.watch(categoryRepositoryProvider));
});

// ═══════════════════════════════════════════════════════════════════
// State Providers
// ═══════════════════════════════════════════════════════════════════

/// Provider para tipo de categoría filtrado
final categoryTypeFilterProvider = StateProvider<CategoryType?>((ref) => null);

/// Provider reactivo para lista de categorías
final categoriesProvider = StreamProvider.autoDispose<Either<Failure, List<Category>>>((ref) {
  final type = ref.watch(categoryTypeFilterProvider);
  final watchCategories = ref.watch(watchCategoriesUseCaseProvider);
  return watchCategories(type: type);
});

/// Provider para obtener categorías como lista (convenience)
final categoryListProvider = Provider<List<Category>>((ref) {
  final categoriesAsync = ref.watch(categoriesProvider);
  return categoriesAsync.when(
    data: (either) => either.fold((_) => [], (cats) => cats),
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Provider para nombres de categorías
final categoryNamesProvider = Provider<List<String>>((ref) {
  final categories = ref.watch(categoryListProvider);
  return categories.map((c) => c.name).toList();
});

/// Provider para buscar categoría por ID
final categoryByIdProvider = Provider.family<Category?, String>((ref, id) {
  final categories = ref.watch(categoryListProvider);
  try {
    return categories.firstWhere((c) => c.id == id);
  } catch (_) {
    return null;
  }
});

/// Provider para buscar categoría por nombre
final categoryByNameProvider = Provider.family<Category?, String>((ref, name) {
  final categories = ref.watch(categoryListProvider);
  try {
    return categories.firstWhere(
      (c) => c.name.toLowerCase() == name.toLowerCase(),
    );
  } catch (_) {
    return null;
  }
});

/// Provider para categorías de gastos
final expenseCategoriesProvider = Provider<List<Category>>((ref) {
  final categories = ref.watch(categoryListProvider);
  return categories.where((c) => c.type.isExpense).toList();
});

/// Provider para categorías de ingresos
final incomeCategoriesProvider = Provider<List<Category>>((ref) {
  final categories = ref.watch(categoryListProvider);
  return categories.where((c) => c.type.isIncome).toList();
});

// ═══════════════════════════════════════════════════════════════════
// Notifier para operaciones CRUD
// ═══════════════════════════════════════════════════════════════════

/// Estado del notifier de categorías
class CategoryState {
  final bool isLoading;
  final String? errorMessage;
  final Category? lastCreated;
  final Category? lastUpdated;
  final String? lastDeletedId;

  const CategoryState({
    this.isLoading = false,
    this.errorMessage,
    this.lastCreated,
    this.lastUpdated,
    this.lastDeletedId,
  });

  CategoryState copyWith({
    bool? isLoading,
    String? errorMessage,
    Category? lastCreated,
    Category? lastUpdated,
    String? lastDeletedId,
  }) {
    return CategoryState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      lastCreated: lastCreated ?? this.lastCreated,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      lastDeletedId: lastDeletedId ?? this.lastDeletedId,
    );
  }
}

/// Notifier para manejar operaciones CRUD de categorías
class CategoryNotifier extends StateNotifier<CategoryState> {
  final CreateCategory _createCategory;
  final UpdateCategory _updateCategory;
  final DeleteCategory _deleteCategory;

  CategoryNotifier({
    required CreateCategory createCategory,
    required UpdateCategory updateCategory,
    required DeleteCategory deleteCategory,
  })  : _createCategory = createCategory,
        _updateCategory = updateCategory,
        _deleteCategory = deleteCategory,
        super(const CategoryState());

  /// Crea una nueva categoría
  Future<bool> create({
    required String name,
    required Color color,
    CategoryType type = CategoryType.expense,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final category = Category.create(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      color: color,
      type: type,
    );

    final result = await _createCategory(category);

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.displayMessage,
        );
        return false;
      },
      (created) {
        state = state.copyWith(
          isLoading: false,
          lastCreated: created,
        );
        return true;
      },
    );
  }

  /// Actualiza una categoría existente
  Future<bool> update(Category category) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _updateCategory(category);

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.displayMessage,
        );
        return false;
      },
      (updated) {
        state = state.copyWith(
          isLoading: false,
          lastUpdated: updated,
        );
        return true;
      },
    );
  }

  /// Elimina una categoría
  Future<bool> delete(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _deleteCategory(id);

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.displayMessage,
        );
        return false;
      },
      (_) {
        state = state.copyWith(
          isLoading: false,
          lastDeletedId: id,
        );
        return true;
      },
    );
  }

  /// Limpia el mensaje de error
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

/// Provider para el notifier de categorías
final categoryNotifierProvider =
    StateNotifierProvider<CategoryNotifier, CategoryState>((ref) {
  return CategoryNotifier(
    createCategory: ref.watch(createCategoryUseCaseProvider),
    updateCategory: ref.watch(updateCategoryUseCaseProvider),
    deleteCategory: ref.watch(deleteCategoryUseCaseProvider),
  );
});

// ═══════════════════════════════════════════════════════════════════
// Legacy compatibility (para migración gradual)
// ═══════════════════════════════════════════════════════════════════

/// Provider de compatibilidad con el modelo antiguo
/// @deprecated Usar categoryListProvider en su lugar
@Deprecated('Usar categoryListProvider o categoriesProvider')
final legacyCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  final result = await ref.watch(getCategoriesUseCaseProvider)();
  return result.fold((_) => [], (cats) => cats);
});
