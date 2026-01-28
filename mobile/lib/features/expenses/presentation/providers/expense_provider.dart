import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:financial_control/features/expenses/data/models/expense_model.dart';
import 'package:financial_control/features/expenses/data/repositories/expense_repository.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository();
});

final expensesProvider = AsyncNotifierProvider<ExpenseNotifier, List<Expense>>(() {
  return ExpenseNotifier();
});

final recurringExpensesProvider = AsyncNotifierProvider<RecurringExpenseNotifier, List<Expense>>(() {
  return RecurringExpenseNotifier();
});

final filteredExpensesProvider = Provider.family<List<Expense>, DateTime?>((ref, selectedDate) {
  final expensesAsync = ref.watch(expensesProvider);
  return expensesAsync.when(
    data: (expenses) {
      if (selectedDate == null) return expenses;
      return expenses.where((expense) {
        return expense.date.month == selectedDate.month &&
               expense.date.year == selectedDate.year;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

final totalExpensesProvider = Provider.family<double, DateTime?>((ref, selectedDate) {
  final expenses = ref.watch(filteredExpensesProvider(selectedDate));
  return expenses.fold(0.0, (sum, e) => sum + e.amount);
});

class ExpenseNotifier extends AsyncNotifier<List<Expense>> {
  late final ExpenseRepository _repository;

  @override
  Future<List<Expense>> build() async {
    _repository = ref.read(expenseRepositoryProvider);
    return await _repository.getAll();
  }

  Future<bool> addExpense(CreateExpenseDto dto) async {
    try {
      final newExpense = await _repository.create(dto);
      state = AsyncData([...state.value ?? [], newExpense]);
      // Si es recurrente, actualizar también la lista de recurrentes
      if (dto.isRecurring) {
        ref.invalidate(recurringExpensesProvider);
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeExpense(String id) async {
    try {
      await _repository.delete(id);
      state = AsyncData(
        (state.value ?? []).where((e) => e.id != id).toList(),
      );
      ref.invalidate(recurringExpensesProvider);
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

class RecurringExpenseNotifier extends AsyncNotifier<List<Expense>> {
  late final ExpenseRepository _repository;

  @override
  Future<List<Expense>> build() async {
    _repository = ref.read(expenseRepositoryProvider);
    return await _repository.getRecurring();
  }

  Future<bool> stopRecurrence(String id) async {
    try {
      await _repository.stopRecurrence(id);
      state = AsyncData(
        (state.value ?? []).where((e) => e.id != id).toList(),
      );
      ref.invalidate(expensesProvider);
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
