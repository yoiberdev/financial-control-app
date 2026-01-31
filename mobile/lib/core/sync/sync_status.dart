import 'package:equatable/equatable.dart';

/// Estado de sincronización de la aplicación
enum SyncState {
  /// No hay sincronización en curso
  idle,
  
  /// Sincronización en progreso
  syncing,
  
  /// Sincronización completada exitosamente
  success,
  
  /// Error durante la sincronización
  error,
  
  /// Esperando conexión para sincronizar
  pendingConnection,
}

/// Información detallada del estado de sincronización
class SyncStatus extends Equatable {
  final SyncState state;
  final DateTime? lastSyncTime;
  final int pendingCount;
  final String? errorMessage;
  final double? progress;

  const SyncStatus({
    this.state = SyncState.idle,
    this.lastSyncTime,
    this.pendingCount = 0,
    this.errorMessage,
    this.progress,
  });

  /// Crea un estado de sincronización en progreso
  factory SyncStatus.syncing({double? progress}) {
    return SyncStatus(
      state: SyncState.syncing,
      progress: progress,
    );
  }

  /// Crea un estado de éxito
  factory SyncStatus.success({int pendingCount = 0}) {
    return SyncStatus(
      state: SyncState.success,
      lastSyncTime: DateTime.now(),
      pendingCount: pendingCount,
    );
  }

  /// Crea un estado de error
  factory SyncStatus.error(String message, {int pendingCount = 0}) {
    return SyncStatus(
      state: SyncState.error,
      errorMessage: message,
      pendingCount: pendingCount,
    );
  }

  /// Crea un estado pendiente de conexión
  factory SyncStatus.pending(int count) {
    return SyncStatus(
      state: SyncState.pendingConnection,
      pendingCount: count,
    );
  }

  bool get isSyncing => state == SyncState.syncing;
  bool get hasError => state == SyncState.error;
  bool get hasPendingChanges => pendingCount > 0;
  bool get isIdle => state == SyncState.idle;

  SyncStatus copyWith({
    SyncState? state,
    DateTime? lastSyncTime,
    int? pendingCount,
    String? errorMessage,
    double? progress,
  }) {
    return SyncStatus(
      state: state ?? this.state,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      pendingCount: pendingCount ?? this.pendingCount,
      errorMessage: errorMessage,
      progress: progress,
    );
  }

  @override
  List<Object?> get props => [state, lastSyncTime, pendingCount, errorMessage, progress];
}
