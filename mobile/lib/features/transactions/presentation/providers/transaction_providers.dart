import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/providers/providers.dart';
import '../../data/datasources/transaction_local_datasource.dart';
import '../../data/datasources/transaction_remote_datasource.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/usecases/usecases.dart';

// ═══════════════════════════════════════════════════════════════════
// Data Sources
// ═══════════════════════════════════════════════════════════════════

/// Provider para el data source local de transacciones
final transactionLocalDataSourceProvider = Provider<TransactionLocalDataSource>((ref) {
  return TransactionLocalDataSourceImpl();
});

/// Provider para el data source remoto de transacciones
final transactionRemoteDataSourceProvider = Provider<TransactionRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return TransactionRemoteDataSourceImpl(dio);
});

// ═══════════════════════════════════════════════════════════════════
// Repository
// ═══════════════════════════════════════════════════════════════════

/// Provider para el repositorio de transacciones
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepositoryImpl(
    localDataSource: ref.watch(transactionLocalDataSourceProvider),
    remoteDataSource: ref.watch(transactionRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

// ═══════════════════════════════════════════════════════════════════
// Use Cases
// ═══════════════════════════════════════════════════════════════════

/// Provider para GetTransactions use case
final getTransactionsUseCaseProvider = Provider<GetTransactions>((ref) {
  return GetTransactions(ref.watch(transactionRepositoryProvider));
});

/// Provider para GetTransactionById use case
final getTransactionByIdUseCaseProvider = Provider<GetTransactionById>((ref) {
  return GetTransactionById(ref.watch(transactionRepositoryProvider));
});

/// Provider para CreateTransaction use case
final createTransactionUseCaseProvider = Provider<CreateTransaction>((ref) {
  return CreateTransaction(ref.watch(transactionRepositoryProvider));
});

/// Provider para UpdateTransaction use case
final updateTransactionUseCaseProvider = Provider<UpdateTransaction>((ref) {
  return UpdateTransaction(ref.watch(transactionRepositoryProvider));
});

/// Provider para DeleteTransaction use case
final deleteTransactionUseCaseProvider = Provider<DeleteTransaction>((ref) {
  return DeleteTransaction(ref.watch(transactionRepositoryProvider));
});

/// Provider para GetTransactionSummary use case
final getTransactionSummaryUseCaseProvider = Provider<GetTransactionSummary>((ref) {
  return GetTransactionSummary(ref.watch(transactionRepositoryProvider));
});

/// Provider para SyncTransactions use case
final syncTransactionsUseCaseProvider = Provider<SyncTransactions>((ref) {
  return SyncTransactions(ref.watch(transactionRepositoryProvider));
});

/// Provider para WatchTransactions use case
final watchTransactionsUseCaseProvider = Provider<WatchTransactions>((ref) {
  return WatchTransactions(ref.watch(transactionRepositoryProvider));
});

// ═══════════════════════════════════════════════════════════════════
// State Providers
// ═══════════════════════════════════════════════════════════════════

/// Estado del filtro de transacciones
final transactionFilterProvider = StateProvider<TransactionFilter>((ref) {
  return TransactionFilter.currentMonth();
});

/// Provider para lista de transacciones (reactivo)
final transactionsProvider = StreamProvider.autoDispose<Either<Failure, List<Transaction>>>((ref) {
  final filter = ref.watch(transactionFilterProvider);
  final watchTransactions = ref.watch(watchTransactionsUseCaseProvider);
  return watchTransactions(filter: filter);
});

/// Provider para obtener transacciones con paginación
final paginatedTransactionsProvider = FutureProvider.autoDispose
    .family<Either<Failure, List<Transaction>>, PaginationParams>((ref, params) async {
  final getTransactions = ref.watch(getTransactionsUseCaseProvider);
  final filter = ref.watch(transactionFilterProvider);

  return getTransactions(
    filter: filter,
    limit: params.limit,
    offset: params.offset,
  );
});

/// Provider para el resumen de transacciones del mes actual
final transactionSummaryProvider = FutureProvider.autoDispose<Either<Failure, TransactionSummary>>((ref) async {
  final getSummary = ref.watch(getTransactionSummaryUseCaseProvider);
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

  return getSummary(startDate: startOfMonth, endDate: endOfMonth);
});

/// Provider para el resumen reactivo al filtro activo
final filteredTransactionSummaryProvider =
    FutureProvider.autoDispose<Either<Failure, TransactionSummary>>((ref) async {
  final getSummary = ref.watch(getTransactionSummaryUseCaseProvider);
  final filter = ref.watch(transactionFilterProvider);

  return getSummary(
    startDate: filter.startDate,
    endDate: filter.endDate,
  );
});

/// Provider para transacciones recientes (últimas 5)
final recentTransactionsProvider = FutureProvider.autoDispose<Either<Failure, List<Transaction>>>((ref) async {
  final getTransactions = ref.watch(getTransactionsUseCaseProvider);
  return getTransactions(limit: 5);
});

/// Provider para transacciones recurrentes activas
final recurringTransactionsProvider = FutureProvider.autoDispose<List<Transaction>>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  final result = await repository.getActiveRecurringTransactions();
  return result.fold(
    (failure) => <Transaction>[],
    (transactions) => transactions,
  );
});

/// Provider para transacciones recurrentes filtradas por tipo
final recurringTransactionsByTypeProvider = Provider.family<AsyncValue<List<Transaction>>, TransactionType>((ref, type) {
  final asyncTransactions = ref.watch(recurringTransactionsProvider);
  return asyncTransactions.whenData(
    (transactions) => transactions.where((t) => t.type == type).toList(),
  );
});

// ═══════════════════════════════════════════════════════════════════
// Notifier para operaciones CRUD
// ═══════════════════════════════════════════════════════════════════

/// Estado del notifier de transacciones
class TransactionState {
  final bool isLoading;
  final String? errorMessage;
  final Transaction? lastCreated;
  final Transaction? lastUpdated;
  final String? lastDeletedId;

  const TransactionState({
    this.isLoading = false,
    this.errorMessage,
    this.lastCreated,
    this.lastUpdated,
    this.lastDeletedId,
  });

  TransactionState copyWith({
    bool? isLoading,
    String? errorMessage,
    Transaction? lastCreated,
    Transaction? lastUpdated,
    String? lastDeletedId,
  }) {
    return TransactionState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      lastCreated: lastCreated ?? this.lastCreated,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      lastDeletedId: lastDeletedId ?? this.lastDeletedId,
    );
  }
}

/// Notifier para manejar operaciones CRUD de transacciones
class TransactionNotifier extends StateNotifier<TransactionState> {
  final CreateTransaction _createTransaction;
  final UpdateTransaction _updateTransaction;
  final DeleteTransaction _deleteTransaction;
  final SyncTransactions _syncTransactions;

  TransactionNotifier({
    required CreateTransaction createTransaction,
    required UpdateTransaction updateTransaction,
    required DeleteTransaction deleteTransaction,
    required SyncTransactions syncTransactions,
  })  : _createTransaction = createTransaction,
        _updateTransaction = updateTransaction,
        _deleteTransaction = deleteTransaction,
        _syncTransactions = syncTransactions,
        super(const TransactionState());

  /// Crea una nueva transacción
  Future<bool> create(CreateTransactionParams params) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _createTransaction(params);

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

  /// Actualiza una transacción existente
  Future<bool> update(UpdateTransactionParams params) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _updateTransaction(params);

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

  /// Elimina una transacción
  Future<bool> delete(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _deleteTransaction(id);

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

  /// Sincroniza transacciones con el servidor
  Future<bool> sync() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _syncTransactions();

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.displayMessage,
        );
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  /// Limpia el mensaje de error
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

/// Provider para el notifier de transacciones
final transactionNotifierProvider =
    StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
  return TransactionNotifier(
    createTransaction: ref.watch(createTransactionUseCaseProvider),
    updateTransaction: ref.watch(updateTransactionUseCaseProvider),
    deleteTransaction: ref.watch(deleteTransactionUseCaseProvider),
    syncTransactions: ref.watch(syncTransactionsUseCaseProvider),
  );
});

// ═══════════════════════════════════════════════════════════════════
// Helper classes
// ═══════════════════════════════════════════════════════════════════

/// Parámetros de paginación
class PaginationParams {
  final int limit;
  final int offset;

  const PaginationParams({
    this.limit = 20,
    this.offset = 0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginationParams &&
          runtimeType == other.runtimeType &&
          limit == other.limit &&
          offset == other.offset;

  @override
  int get hashCode => limit.hashCode ^ offset.hashCode;
}
