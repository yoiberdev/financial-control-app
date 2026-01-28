import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:financial_control/features/budgets/data/models/budget_model.dart';
import 'package:financial_control/features/budgets/data/repositories/budget_repository.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository();
});

final budgetsProvider = AsyncNotifierProvider<BudgetNotifier, List<Budget>>(() {
  return BudgetNotifier();
});

class BudgetNotifier extends AsyncNotifier<List<Budget>> {
  late final BudgetRepository _repository;

  @override
  Future<List<Budget>> build() async {
    _repository = ref.read(budgetRepositoryProvider);
    return await _repository.getAll();
  }

  Future<bool> addBudget(CreateBudgetDto dto) async {
    try {
      final newBudget = await _repository.create(dto);
      state = AsyncData([...state.value ?? [], newBudget]);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateBudget(String id, UpdateBudgetDto dto) async {
    try {
      final updatedBudget = await _repository.update(id, dto);
      state = AsyncData(
        (state.value ?? []).map((b) => b.id == id ? updatedBudget : b).toList(),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeBudget(String id) async {
    try {
      await _repository.delete(id);
      state = AsyncData(
        (state.value ?? []).where((b) => b.id != id).toList(),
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
