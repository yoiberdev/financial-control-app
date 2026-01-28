import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:financial_control/features/incomes/data/models/income_model.dart';
import 'package:financial_control/features/incomes/data/repositories/income_repository.dart';

final incomeRepositoryProvider = Provider<IncomeRepository>((ref) {
  return IncomeRepository();
});

final incomesProvider = AsyncNotifierProvider<IncomeNotifier, List<Income>>(() {
  return IncomeNotifier();
});

final recurringIncomesProvider = AsyncNotifierProvider<RecurringIncomeNotifier, List<Income>>(() {
  return RecurringIncomeNotifier();
});

final filteredIncomesProvider = Provider.family<List<Income>, DateTime?>((ref, selectedDate) {
  final incomesAsync = ref.watch(incomesProvider);
  return incomesAsync.when(
    data: (incomes) {
      if (selectedDate == null) return incomes;
      return incomes.where((income) {
        return income.date.month == selectedDate.month &&
               income.date.year == selectedDate.year;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

final totalIncomesProvider = Provider.family<double, DateTime?>((ref, selectedDate) {
  final incomes = ref.watch(filteredIncomesProvider(selectedDate));
  return incomes.fold(0.0, (sum, i) => sum + i.amount);
});

class IncomeNotifier extends AsyncNotifier<List<Income>> {
  late final IncomeRepository _repository;

  @override
  Future<List<Income>> build() async {
    _repository = ref.read(incomeRepositoryProvider);
    return await _repository.getAll();
  }

  Future<bool> addIncome(CreateIncomeDto dto) async {
    try {
      final newIncome = await _repository.create(dto);
      state = AsyncData([...state.value ?? [], newIncome]);
      if (dto.isRecurring) {
        ref.invalidate(recurringIncomesProvider);
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeIncome(String id) async {
    try {
      await _repository.delete(id);
      state = AsyncData(
        (state.value ?? []).where((i) => i.id != id).toList(),
      );
      ref.invalidate(recurringIncomesProvider);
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

class RecurringIncomeNotifier extends AsyncNotifier<List<Income>> {
  late final IncomeRepository _repository;

  @override
  Future<List<Income>> build() async {
    _repository = ref.read(incomeRepositoryProvider);
    return await _repository.getRecurring();
  }

  Future<bool> stopRecurrence(String id) async {
    try {
      await _repository.stopRecurrence(id);
      state = AsyncData(
        (state.value ?? []).where((i) => i.id != id).toList(),
      );
      ref.invalidate(incomesProvider);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _repository.getRecurring());
  }
}
