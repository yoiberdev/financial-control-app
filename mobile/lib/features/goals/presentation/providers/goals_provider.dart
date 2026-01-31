import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/providers/providers.dart';
import '../../data/datasources/goal_local_datasource.dart';
import '../../data/datasources/goal_remote_datasource.dart';
import '../../data/repositories/goal_repository_impl.dart';
import '../../domain/entities/goal.dart';
import '../../domain/repositories/goal_repository.dart';
import '../../domain/usecases/usecases.dart';

// ═══════════════════════════════════════════════════════════════════
// Data Sources
// ═══════════════════════════════════════════════════════════════════

/// Provider para el data source local de metas
final goalLocalDataSourceProvider = Provider<GoalLocalDataSource>((ref) {
  return GoalLocalDataSourceImpl();
});

/// Provider para el data source remoto de metas
final goalRemoteDataSourceProvider = Provider<GoalRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return GoalRemoteDataSourceImpl(dio);
});

// ═══════════════════════════════════════════════════════════════════
// Repository
// ═══════════════════════════════════════════════════════════════════

/// Provider para el repositorio de metas
final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepositoryImpl(
    localDataSource: ref.watch(goalLocalDataSourceProvider),
    remoteDataSource: ref.watch(goalRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

// ═══════════════════════════════════════════════════════════════════
// Use Cases
// ═══════════════════════════════════════════════════════════════════

/// Provider para GetGoals use case
final getGoalsUseCaseProvider = Provider<GetGoals>((ref) {
  return GetGoals(ref.watch(goalRepositoryProvider));
});

/// Provider para GetGoalById use case
final getGoalByIdUseCaseProvider = Provider<GetGoalById>((ref) {
  return GetGoalById(ref.watch(goalRepositoryProvider));
});

/// Provider para GetGoalsSummary use case
final getGoalsSummaryUseCaseProvider = Provider<GetGoalsSummary>((ref) {
  return GetGoalsSummary(ref.watch(goalRepositoryProvider));
});

/// Provider para CreateGoal use case
final createGoalUseCaseProvider = Provider<CreateGoal>((ref) {
  return CreateGoal(ref.watch(goalRepositoryProvider));
});

/// Provider para DepositToGoal use case
final depositToGoalUseCaseProvider = Provider<DepositToGoal>((ref) {
  return DepositToGoal(ref.watch(goalRepositoryProvider));
});

/// Provider para WithdrawFromGoal use case
final withdrawFromGoalUseCaseProvider = Provider<WithdrawFromGoal>((ref) {
  return WithdrawFromGoal(ref.watch(goalRepositoryProvider));
});

/// Provider para DeleteGoal use case
final deleteGoalUseCaseProvider = Provider<DeleteGoal>((ref) {
  return DeleteGoal(ref.watch(goalRepositoryProvider));
});

/// Provider para WatchGoals use case
final watchGoalsUseCaseProvider = Provider<WatchGoals>((ref) {
  return WatchGoals(ref.watch(goalRepositoryProvider));
});

// ═══════════════════════════════════════════════════════════════════
// State Providers
// ═══════════════════════════════════════════════════════════════════

/// Estado del filtro de metas
final goalFilterProvider = StateProvider<GoalFilter>((ref) {
  return GoalFilter.active;
});

/// Provider para lista de metas (reactivo)
final goalsProvider = StreamProvider.autoDispose<Either<Failure, List<Goal>>>((ref) {
  final filter = ref.watch(goalFilterProvider);
  final watchGoals = ref.watch(watchGoalsUseCaseProvider);
  return watchGoals(filter: filter);
});

/// Provider para el resumen de metas
final goalsSummaryProvider = FutureProvider.autoDispose<Either<Failure, GoalsSummary>>((ref) async {
  final getSummary = ref.watch(getGoalsSummaryUseCaseProvider);
  return getSummary();
});

/// Provider para obtener una meta específica
final goalByIdProvider = FutureProvider.autoDispose
    .family<Either<Failure, Goal>, String>((ref, id) async {
  final getGoalById = ref.watch(getGoalByIdUseCaseProvider);
  return getGoalById(id);
});

// ═══════════════════════════════════════════════════════════════════
// Notifier para operaciones CRUD
// ═══════════════════════════════════════════════════════════════════

/// Estado del notifier de metas
class GoalState {
  final bool isLoading;
  final String? errorMessage;
  final Goal? lastCreated;
  final Goal? lastUpdated;
  final String? lastDeletedId;

  const GoalState({
    this.isLoading = false,
    this.errorMessage,
    this.lastCreated,
    this.lastUpdated,
    this.lastDeletedId,
  });

  GoalState copyWith({
    bool? isLoading,
    String? errorMessage,
    Goal? lastCreated,
    Goal? lastUpdated,
    String? lastDeletedId,
  }) {
    return GoalState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      lastCreated: lastCreated ?? this.lastCreated,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      lastDeletedId: lastDeletedId ?? this.lastDeletedId,
    );
  }
}

/// Notifier para manejar operaciones CRUD de metas
class GoalNotifier extends StateNotifier<GoalState> {
  final CreateGoal _createGoal;
  final DepositToGoal _depositToGoal;
  final WithdrawFromGoal _withdrawFromGoal;
  final DeleteGoal _deleteGoal;

  GoalNotifier({
    required CreateGoal createGoal,
    required DepositToGoal depositToGoal,
    required WithdrawFromGoal withdrawFromGoal,
    required DeleteGoal deleteGoal,
  })  : _createGoal = createGoal,
        _depositToGoal = depositToGoal,
        _withdrawFromGoal = withdrawFromGoal,
        _deleteGoal = deleteGoal,
        super(const GoalState());

  /// Crea una nueva meta
  Future<bool> create(CreateGoalParams params) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _createGoal(params);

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

  /// Deposita dinero en una meta
  Future<bool> deposit(DepositToGoalParams params) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _depositToGoal(params);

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

  /// Retira dinero de una meta
  Future<bool> withdraw(WithdrawFromGoalParams params) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _withdrawFromGoal(params);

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

  /// Elimina una meta
  Future<bool> delete(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _deleteGoal(id);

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

/// Provider para el notifier de metas
final goalNotifierProvider = StateNotifierProvider<GoalNotifier, GoalState>((ref) {
  return GoalNotifier(
    createGoal: ref.watch(createGoalUseCaseProvider),
    depositToGoal: ref.watch(depositToGoalUseCaseProvider),
    withdrawFromGoal: ref.watch(withdrawFromGoalUseCaseProvider),
    deleteGoal: ref.watch(deleteGoalUseCaseProvider),
  );
});
