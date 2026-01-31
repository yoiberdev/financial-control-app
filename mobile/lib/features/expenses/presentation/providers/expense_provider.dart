import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:financial_control/features/expenses/data/models/expense_model.dart';
import 'package:financial_control/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:financial_control/features/transactions/domain/entities/transaction.dart';
import 'package:financial_control/features/transactions/domain/usecases/usecases.dart';

/// Convierte una Transaction de dominio a Expense del modelo legacy
Expense _transactionToExpense(Transaction t) {
  return Expense(
    id: t.id,
    title: t.description,
    amount: t.amount,
    category: t.categoryId,
    date: t.date,
    isRecurring: t.isRecurring,
    frequency: t.recurrenceFrequency != null 
        ? _mapFrequency(t.recurrenceFrequency!) 
        : null,
    nextOccurrence: null,
    createdAt: t.createdAt,
    updatedAt: t.updatedAt,
  );
}

/// Mapea RecurrenceFrequency a Frequency
dynamic _mapFrequency(RecurrenceFrequency freq) {
  // This is a bridge until full migration - returns the string value
  return freq.name;
}

/// Provider principal de gastos (AsyncNotifier para compatibilidad)
final expensesProvider = AsyncNotifierProvider<ExpenseNotifier, List<Expense>>(() {
  return ExpenseNotifier();
});

/// Provider para gastos recurrentes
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

/// Notifier para operaciones de gastos usando el sistema unificado de transacciones
class ExpenseNotifier extends AsyncNotifier<List<Expense>> {
  @override
  Future<List<Expense>> build() async {
    final transactionsAsync = await ref.watch(
      paginatedTransactionsProvider(const PaginationParams(limit: 1000, offset: 0)).future,
    );
    
    return transactionsAsync.fold(
      (failure) => [],
      (transactions) => transactions
          .where((t) => t.type == TransactionType.expense && !t.isDeleted)
          .map(_transactionToExpense)
          .toList(),
    );
  }

  Future<bool> addExpense(CreateExpenseDto dto) async {
    try {
      final notifier = ref.read(transactionNotifierProvider.notifier);
      final success = await notifier.create(CreateTransactionParams(
        type: TransactionType.expense,
        amount: dto.amount,
        description: dto.title,
        categoryId: dto.category,
        date: dto.date,
        isRecurring: dto.isRecurring,
        recurrenceFrequency: dto.frequency != null
            ? _mapDtoFrequency(dto.frequency!.value)
            : null,
      ));
      
      if (success) {
        ref.invalidate(expensesProvider);
        if (dto.isRecurring) {
          ref.invalidate(recurringExpensesProvider);
        }
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeExpense(String id) async {
    try {
      final notifier = ref.read(transactionNotifierProvider.notifier);
      final success = await notifier.delete(id);
      
      if (success) {
        ref.invalidate(expensesProvider);
        ref.invalidate(recurringExpensesProvider);
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  Future<void> refresh() async {
    ref.invalidate(expensesProvider);
  }
}

RecurrenceFrequency? _mapDtoFrequency(String? freq) {
  if (freq == null) return null;
  switch (freq.toLowerCase()) {
    case 'daily':
      return RecurrenceFrequency.daily;
    case 'weekly':
      return RecurrenceFrequency.weekly;
    case 'biweekly':
      return RecurrenceFrequency.biweekly;
    case 'monthly':
      return RecurrenceFrequency.monthly;
    case 'yearly':
      return RecurrenceFrequency.yearly;
    default:
      return null;
  }
}

class RecurringExpenseNotifier extends AsyncNotifier<List<Expense>> {
  @override
  Future<List<Expense>> build() async {
    final transactionsAsync = await ref.watch(
      paginatedTransactionsProvider(const PaginationParams(limit: 1000, offset: 0)).future,
    );
    
    return transactionsAsync.fold(
      (failure) => [],
      (transactions) => transactions
          .where((t) => t.type == TransactionType.expense && t.isRecurring && !t.isDeleted)
          .map(_transactionToExpense)
          .toList(),
    );
  }

  Future<bool> stopRecurrence(String id) async {
    try {
      final repo = ref.read(transactionRepositoryProvider);
      final result = await repo.stopRecurrence(id);
      
      return result.fold(
        (failure) => false,
        (_) {
          ref.invalidate(recurringExpensesProvider);
          ref.invalidate(expensesProvider);
          return true;
        },
      );
    } catch (e) {
      return false;
    }
  }

  Future<void> refresh() async {
    ref.invalidate(recurringExpensesProvider);
  }
}
