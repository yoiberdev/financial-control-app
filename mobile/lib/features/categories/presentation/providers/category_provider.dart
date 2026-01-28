import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:financial_control/features/categories/data/models/category_model.dart';
import 'package:financial_control/features/categories/data/repositories/category_repository.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository();
});

final categoriesProvider = AsyncNotifierProvider<CategoryNotifier, List<Category>>(() {
  return CategoryNotifier();
});

final categoryNamesProvider = Provider<List<String>>((ref) {
  final categoriesAsync = ref.watch(categoriesProvider);
  return categoriesAsync.when(
    data: (categories) => categories.map((c) => c.name).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

class CategoryNotifier extends AsyncNotifier<List<Category>> {
  late final CategoryRepository _repository;

  @override
  Future<List<Category>> build() async {
    _repository = ref.read(categoryRepositoryProvider);
    return await _repository.getAll();
  }

  Future<bool> addCategory(CreateCategoryDto dto) async {
    try {
      final newCategory = await _repository.create(dto);
      state = AsyncData([...state.value ?? [], newCategory]);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateCategory(String id, UpdateCategoryDto dto) async {
    try {
      final updatedCategory = await _repository.update(id, dto);
      state = AsyncData(
        (state.value ?? []).map((c) => c.id == id ? updatedCategory : c).toList(),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeCategory(String id) async {
    try {
      await _repository.delete(id);
      state = AsyncData(
        (state.value ?? []).where((c) => c.id != id).toList(),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _repository.getAll());
  }
}
