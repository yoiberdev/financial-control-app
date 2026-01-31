import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:financial_control/features/incomes/data/models/income_model.dart';
import 'package:financial_control/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:financial_control/features/transactions/domain/entities/transaction.dart';
import 'package:financial_control/features/transactions/domain/usecases/usecases.dart';

/// Convierte una Transaction de dominio a Income del modelo legacy
Income _transactionToIncome(Transaction t) {
  return Income(
    id: t.id,
    title: t.description,
    amount: t.amount,
    source: t.categoryId,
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

/// Provider principal de ingresos (AsyncNotifier para compatibilidad)
final incomesProvider = AsyncNotifierProvider<IncomeNotifier, List<Income>>(() {
  return IncomeNotifier();
});

/// Provider para ingresos recurrentes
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

/// Notifier para operaciones de ingresos usando el sistema unificado de transacciones
class IncomeNotifier extends AsyncNotifier<List<Income>> {
  @override
  Future<List<Income>> build() async {
    final transactionsAsync = await ref.watch(
      paginatedTransactionsProvider(const PaginationParams(limit: 1000, offset: 0)).future,
    );
    
    return transactionsAsync.fold(
      (failure) => [],
      (transactions) => transactions
          .where((t) => t.type == TransactionType.income && !t.isDeleted)
          .map(_transactionToIncome)
          .toList(),
    );
  }

  Future<bool> addIncome(CreateIncomeDto dto) async {
    try {
      final notifier = ref.read(transactionNotifierProvider.notifier);
      final success = await notifier.create(CreateTransactionParams(
        type: TransactionType.income,
        amount: dto.amount,
        description: dto.title,
        categoryId: dto.source,
        date: dto.date,
        isRecurring: dto.isRecurring,
        recurrenceFrequency: dto.frequency != null
            ? _mapDtoFrequency(dto.frequency!.value)
            : null,
      ));
      
      if (success) {
        ref.invalidate(incomesProvider);
        if (dto.isRecurring) {
          ref.invalidate(recurringIncomesProvider);
        }
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeIncome(String id) async {
    try {
      final notifier = ref.read(transactionNotifierProvider.notifier);
      final success = await notifier.delete(id);
      
      if (success) {
        ref.invalidate(incomesProvider);
        ref.invalidate(recurringIncomesProvider);
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  Future<void> refresh() async {
    ref.invalidate(incomesProvider);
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

class RecurringIncomeNotifier extends AsyncNotifier<List<Income>> {
  @override
  Future<List<Income>> build() async {
    final transactionsAsync = await ref.watch(
      paginatedTransactionsProvider(const PaginationParams(limit: 1000, offset: 0)).future,
    );
    
    return transactionsAsync.fold(
      (failure) => [],
      (transactions) => transactions
          .where((t) => t.type == TransactionType.income && t.isRecurring && !t.isDeleted)
          .map(_transactionToIncome)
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
          ref.invalidate(recurringIncomesProvider);
          ref.invalidate(incomesProvider);
          return true;
        },
      );
    } catch (e) {
      return false;
    }
  }

  Future<void> refresh() async {
    ref.invalidate(recurringIncomesProvider);
  }
}
