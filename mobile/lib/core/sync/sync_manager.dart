import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../errors/failures.dart';
import '../network/network_info.dart';
import '../../features/transactions/domain/repositories/transaction_repository.dart';
import '../../features/goals/domain/repositories/goal_repository.dart';
import '../../features/budgets/domain/repositories/budget_repository.dart';
import 'sync_status.dart';

/// Gestor de sincronización automática entre local y remoto
class SyncManager {
  final TransactionRepository _transactionRepository;
  final GoalRepository _goalRepository;
  final BudgetRepository _budgetRepository;
  final NetworkInfo _networkInfo;

  final _statusController = StreamController<SyncStatus>.broadcast();
  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _periodicSyncTimer;
  
  SyncStatus _currentStatus = const SyncStatus();
  bool _isSyncing = false;

  /// Intervalo de sincronización periódica (15 minutos)
  static const Duration syncInterval = Duration(minutes: 15);

  SyncManager({
    required TransactionRepository transactionRepository,
    required GoalRepository goalRepository,
    required BudgetRepository budgetRepository,
    required NetworkInfo networkInfo,
  })  : _transactionRepository = transactionRepository,
        _goalRepository = goalRepository,
        _budgetRepository = budgetRepository,
        _networkInfo = networkInfo;

  /// Stream del estado de sincronización
  Stream<SyncStatus> get statusStream => _statusController.stream;

  /// Estado actual de sincronización
  SyncStatus get currentStatus => _currentStatus;

  /// Inicia el gestor de sincronización
  void start() {
    debugPrint('[SyncManager] Starting sync manager...');
    
    // Escuchar cambios de conectividad
    _connectivitySubscription = _networkInfo.onConnectivityChanged.listen(
      _onConnectivityChanged,
    );

    // Iniciar sincronización periódica
    _periodicSyncTimer = Timer.periodic(syncInterval, (_) => syncAll());

    // Verificar si hay cambios pendientes al iniciar
    _checkPendingChanges();
  }

  /// Detiene el gestor de sincronización
  void stop() {
    debugPrint('[SyncManager] Stopping sync manager...');
    _connectivitySubscription?.cancel();
    _periodicSyncTimer?.cancel();
    _statusController.close();
  }

  /// Maneja cambios de conectividad
  Future<void> _onConnectivityChanged(bool isConnected) async {
    debugPrint('[SyncManager] Connectivity changed: ${isConnected ? "online" : "offline"}');
    
    if (isConnected && _currentStatus.hasPendingChanges) {
      // Reconectado con cambios pendientes - sincronizar
      await syncAll();
    }
  }

  /// Verifica cambios pendientes de sincronización
  Future<void> _checkPendingChanges() async {
    final unsyncedResult = await _transactionRepository.getUnsyncedTransactions();
    
    unsyncedResult.fold(
      (failure) => debugPrint('[SyncManager] Error checking pending: ${failure.displayMessage}'),
      (unsynced) {
        if (unsynced.isNotEmpty) {
          _updateStatus(SyncStatus.pending(unsynced.length));
          debugPrint('[SyncManager] Found ${unsynced.length} pending transactions');
        }
      },
    );
  }

  /// Sincroniza todos los datos
  Future<Either<Failure, void>> syncAll() async {
    if (_isSyncing) {
      debugPrint('[SyncManager] Sync already in progress, skipping...');
      return const Right(null);
    }

    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) {
      debugPrint('[SyncManager] No connection, marking as pending...');
      await _checkPendingChanges();
      return const Left(Failure.network(message: 'Sin conexión'));
    }

    _isSyncing = true;
    _updateStatus(SyncStatus.syncing(progress: 0.0));
    debugPrint('[SyncManager] Starting full sync...');

    try {
      // 1. Sincronizar transacciones (33%)
      _updateStatus(SyncStatus.syncing(progress: 0.1));
      final transactionsResult = await _transactionRepository.syncTransactions();
      
      if (transactionsResult.isLeft()) {
        final failure = transactionsResult.getLeft().toNullable()!;
        _updateStatus(SyncStatus.error(
          'Error sincronizando transacciones: ${failure.displayMessage}',
        ));
        _isSyncing = false;
        return Left(failure);
      }
      debugPrint('[SyncManager] Transactions synced');

      // 2. Sincronizar metas (66%)
      _updateStatus(SyncStatus.syncing(progress: 0.4));
      final goalsResult = await _goalRepository.syncGoals();
      
      if (goalsResult.isLeft()) {
        debugPrint('[SyncManager] Warning: Goals sync failed, continuing...');
      } else {
        debugPrint('[SyncManager] Goals synced');
      }

      // 3. Sincronizar presupuestos (100%)
      _updateStatus(SyncStatus.syncing(progress: 0.7));
      final budgetsResult = await _budgetRepository.syncBudgets();
      
      if (budgetsResult.isLeft()) {
        debugPrint('[SyncManager] Warning: Budgets sync failed, continuing...');
      } else {
        debugPrint('[SyncManager] Budgets synced');
      }

      // Verificar si quedan cambios pendientes
      await _checkPendingChanges();
      
      _updateStatus(SyncStatus.success(pendingCount: _currentStatus.pendingCount));
      debugPrint('[SyncManager] Full sync completed successfully');
      
      _isSyncing = false;
      return const Right(null);
      
    } catch (e) {
      debugPrint('[SyncManager] Unexpected error during sync: $e');
      _updateStatus(SyncStatus.error('Error inesperado: $e'));
      _isSyncing = false;
      return Left(Failure.unexpected(message: e.toString()));
    }
  }

  /// Sincroniza solo transacciones
  Future<Either<Failure, void>> syncTransactions() async {
    if (_isSyncing) return const Right(null);
    
    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) {
      return const Left(Failure.network(message: 'Sin conexión'));
    }

    _isSyncing = true;
    _updateStatus(SyncStatus.syncing());
    
    final result = await _transactionRepository.syncTransactions();
    
    result.fold(
      (failure) => _updateStatus(SyncStatus.error(failure.displayMessage)),
      (_) => _updateStatus(SyncStatus.success()),
    );
    
    _isSyncing = false;
    return result;
  }

  /// Fuerza una sincronización inmediata
  Future<Either<Failure, void>> forceSync() async {
    debugPrint('[SyncManager] Force sync requested');
    return syncAll();
  }

  void _updateStatus(SyncStatus status) {
    _currentStatus = status;
    _statusController.add(status);
  }
}
