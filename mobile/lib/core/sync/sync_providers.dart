import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/failures.dart';
import '../providers/connectivity_provider.dart';
import '../../features/transactions/presentation/providers/transaction_providers.dart';
import '../../features/goals/presentation/providers/goals_provider.dart';
import '../../features/budgets/presentation/providers/budget_providers.dart';
import 'sync_manager.dart';
import 'sync_status.dart';

/// Provider para el SyncManager
final syncManagerProvider = Provider<SyncManager>((ref) {
  final manager = SyncManager(
    transactionRepository: ref.watch(transactionRepositoryProvider),
    goalRepository: ref.watch(goalRepositoryProvider),
    budgetRepository: ref.watch(budgetRepositoryProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
  
  // Iniciar al crear
  manager.start();
  
  // Limpiar al destruir
  ref.onDispose(() => manager.stop());
  
  return manager;
});

/// Provider para el stream de estado de sincronización
final syncStatusStreamProvider = StreamProvider<SyncStatus>((ref) {
  final syncManager = ref.watch(syncManagerProvider);
  return syncManager.statusStream;
});

/// Provider para el estado actual de sincronización
final syncStatusProvider = Provider<SyncStatus>((ref) {
  final asyncStatus = ref.watch(syncStatusStreamProvider);
  return asyncStatus.when(
    data: (status) => status,
    loading: () => const SyncStatus(),
    error: (_, __) => const SyncStatus(state: SyncState.error),
  );
});

/// Provider para verificar si hay sincronización en curso
final isSyncingProvider = Provider<bool>((ref) {
  final status = ref.watch(syncStatusProvider);
  return status.isSyncing;
});

/// Provider para la cantidad de cambios pendientes
final pendingSyncCountProvider = Provider<int>((ref) {
  final status = ref.watch(syncStatusProvider);
  return status.pendingCount;
});

/// Notifier para controlar sincronización manualmente
class SyncControlNotifier extends StateNotifier<SyncStatus> {
  final SyncManager _syncManager;

  SyncControlNotifier(this._syncManager) : super(const SyncStatus());

  Future<void> syncNow() async {
    state = SyncStatus.syncing();
    final result = await _syncManager.forceSync();
    state = result.fold(
      (failure) => SyncStatus.error(failure.displayMessage),
      (_) => SyncStatus.success(),
    );
  }

  Future<void> syncTransactions() async {
    state = SyncStatus.syncing();
    final result = await _syncManager.syncTransactions();
    state = result.fold(
      (failure) => SyncStatus.error(failure.displayMessage),
      (_) => SyncStatus.success(),
    );
  }
}

/// Provider para el notifier de control de sync
final syncControlProvider = StateNotifierProvider<SyncControlNotifier, SyncStatus>((ref) {
  final syncManager = ref.watch(syncManagerProvider);
  return SyncControlNotifier(syncManager);
});
