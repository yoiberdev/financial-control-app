import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:financial_control/features/savings/data/models/saving_model.dart';
import 'package:financial_control/features/savings/data/repositories/saving_repository.dart';

final savingRepositoryProvider = Provider<SavingRepository>((ref) {
  return SavingRepository();
});

final savingsProvider = AsyncNotifierProvider<SavingNotifier, List<SavingGoal>>(() {
  return SavingNotifier();
});

final totalSavingsProvider = Provider<double>((ref) {
  final savingsAsync = ref.watch(savingsProvider);
  return savingsAsync.when(
    data: (savings) => savings.fold(0.0, (sum, s) => sum + s.currentAmount),
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

class SavingNotifier extends AsyncNotifier<List<SavingGoal>> {
  late final SavingRepository _repository;

  @override
  Future<List<SavingGoal>> build() async {
    _repository = ref.read(savingRepositoryProvider);
    return await _repository.getAll();
  }

  Future<bool> addSavingGoal(CreateSavingGoalDto dto) async {
    try {
      final newSaving = await _repository.create(dto);
      state = AsyncData([...state.value ?? [], newSaving]);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateSavingGoal(String id, UpdateSavingGoalDto dto) async {
    try {
      final updatedSaving = await _repository.update(id, dto);
      state = AsyncData(
        (state.value ?? []).map((s) => s.id == id ? updatedSaving : s).toList(),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeSavingGoal(String id) async {
    try {
      await _repository.delete(id);
      state = AsyncData(
        (state.value ?? []).where((s) => s.id != id).toList(),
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
