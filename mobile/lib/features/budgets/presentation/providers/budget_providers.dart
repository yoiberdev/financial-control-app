import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/providers/providers.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../data/datasources/budget_local_datasource.dart';
import '../../data/datasources/budget_remote_datasource.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart' as domain;
import '../../domain/usecases/usecases.dart';

// ═══════════════════════════════════════════════════════════════════
// Data Sources
// ═══════════════════════════════════════════════════════════════════

final budgetLocalDataSourceProvider = Provider<BudgetLocalDataSource>((ref) {
  return BudgetLocalDataSourceImpl();
});

final budgetRemoteDataSourceProvider = Provider<BudgetRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return BudgetRemoteDataSourceImpl(dio);
});

// ═══════════════════════════════════════════════════════════════════
// Repository
// ═══════════════════════════════════════════════════════════════════

final budgetRepositoryProvider = Provider<domain.BudgetRepository>((ref) {
  return BudgetRepositoryImpl(
    localDataSource: ref.watch(budgetLocalDataSourceProvider),
    remoteDataSource: ref.watch(budgetRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

// ═══════════════════════════════════════════════════════════════════
// Use Cases
// ═══════════════════════════════════════════════════════════════════

final getBudgetsUseCaseProvider = Provider<GetBudgets>((ref) {
  return GetBudgets(ref.watch(budgetRepositoryProvider));
});

final getBudgetByIdUseCaseProvider = Provider<GetBudgetById>((ref) {
  return GetBudgetById(ref.watch(budgetRepositoryProvider));
});

final createBudgetUseCaseProvider = Provider<CreateBudget>((ref) {
  return CreateBudget(ref.watch(budgetRepositoryProvider));
});

final updateBudgetUseCaseProvider = Provider<UpdateBudget>((ref) {
  return UpdateBudget(ref.watch(budgetRepositoryProvider));
});

final deleteBudgetUseCaseProvider = Provider<DeleteBudget>((ref) {
  return DeleteBudget(ref.watch(budgetRepositoryProvider));
});

final watchBudgetsUseCaseProvider = Provider<WatchBudgets>((ref) {
  return WatchBudgets(ref.watch(budgetRepositoryProvider));
});

// ═══════════════════════════════════════════════════════════════════
// State Providers
// ═══════════════════════════════════════════════════════════════════

/// Filtro activo de presupuestos
final budgetFilterProvider = StateProvider<BudgetFilter>((ref) {
  return BudgetFilter.active;
});

/// Stream reactivo de presupuestos
final budgetsStreamProvider = StreamProvider.autoDispose<Either<Failure, List<Budget>>>((ref) {
  final filter = ref.watch(budgetFilterProvider);
  final watchBudgets = ref.watch(watchBudgetsUseCaseProvider);
  return watchBudgets(filter: filter);
});

/// Resumen de gastos por período para cálculo de presupuestos
/// Retorna TransactionSummary con byCategory para saber cuánto se gastó en cada categoría
final periodSpendingProvider =
    FutureProvider.autoDispose.family<Either<Failure, TransactionSummary>, BudgetPeriod>(
  (ref, period) async {
    final getSummary = ref.watch(getTransactionSummaryUseCaseProvider);
    final now = DateTime.now();

    late DateTime startDate;
    late DateTime endDate;

    switch (period) {
      case BudgetPeriod.monthly:
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
      case BudgetPeriod.yearly:
        startDate = DateTime(now.year, 1, 1);
        endDate = DateTime(now.year, 12, 31, 23, 59, 59);
    }

    return getSummary(startDate: startDate, endDate: endDate);
  },
);

// ═══════════════════════════════════════════════════════════════════
// CRUD Notifier
// ═══════════════════════════════════════════════════════════════════

/// Estado del notifier de presupuestos
class BudgetState {
  final bool isLoading;
  final String? errorMessage;
  final Budget? lastCreated;
  final Budget? lastUpdated;
  final String? lastDeletedId;

  const BudgetState({
    this.isLoading = false,
    this.errorMessage,
    this.lastCreated,
    this.lastUpdated,
    this.lastDeletedId,
  });

  BudgetState copyWith({
    bool? isLoading,
    String? errorMessage,
    Budget? lastCreated,
    Budget? lastUpdated,
    String? lastDeletedId,
  }) {
    return BudgetState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      lastCreated: lastCreated ?? this.lastCreated,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      lastDeletedId: lastDeletedId ?? this.lastDeletedId,
    );
  }
}

/// Notifier para manejar operaciones CRUD de presupuestos
class BudgetNotifier extends StateNotifier<BudgetState> {
  final CreateBudget _createBudget;
  final UpdateBudget _updateBudget;
  final DeleteBudget _deleteBudget;

  BudgetNotifier({
    required CreateBudget createBudget,
    required UpdateBudget updateBudget,
    required DeleteBudget deleteBudget,
  })  : _createBudget = createBudget,
        _updateBudget = updateBudget,
        _deleteBudget = deleteBudget,
        super(const BudgetState());

  Future<bool> create(CreateBudgetParams params) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _createBudget(params);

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

  Future<bool> update(UpdateBudgetParams params) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _updateBudget(params);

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

  Future<bool> delete(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _deleteBudget(id);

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

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

/// Provider para el notifier de presupuestos
final budgetNotifierProvider = StateNotifierProvider<BudgetNotifier, BudgetState>((ref) {
  return BudgetNotifier(
    createBudget: ref.watch(createBudgetUseCaseProvider),
    updateBudget: ref.watch(updateBudgetUseCaseProvider),
    deleteBudget: ref.watch(deleteBudgetUseCaseProvider),
  );
});


