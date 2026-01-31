import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/connectivity_provider.dart';
import '../../core/network/network_info.dart';
import '../../core/sync/sync_providers.dart';
import '../../core/sync/sync_status.dart';

/// Banner mejorado que muestra estado offline y sincronización
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivityStatus = ref.watch(connectivityNotifierProvider);
    final syncStatus = ref.watch(syncStatusProvider);

    // Determinar qué mostrar
    final isOffline = connectivityStatus == ConnectionStatus.offline;
    final isSyncing = syncStatus.isSyncing;
    final hasPending = syncStatus.pendingCount > 0;
    final hasError = syncStatus.hasError;

    // No mostrar nada si todo está bien
    if (!isOffline && !isSyncing && !hasPending && !hasError) {
      return const SizedBox.shrink();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      color: _getBannerColor(isOffline, hasError, isSyncing, hasPending),
      child: SafeArea(
        bottom: false,
        child: AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildIcon(isOffline, hasError, isSyncing),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _getMessage(isOffline, hasError, isSyncing, hasPending, syncStatus),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (hasPending && !isSyncing && !isOffline) ...[
                  const SizedBox(width: 12),
                  _SyncButton(ref: ref),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getBannerColor(bool isOffline, bool hasError, bool isSyncing, bool hasPending) {
    if (isOffline) return Colors.orange.shade700;
    if (hasError) return Colors.red.shade600;
    if (isSyncing) return Colors.blue.shade600;
    if (hasPending) return Colors.amber.shade700;
    return Colors.transparent;
  }

  Widget _buildIcon(bool isOffline, bool hasError, bool isSyncing) {
    if (isOffline) {
      return const Icon(Icons.wifi_off, color: Colors.white, size: 16);
    }
    if (hasError) {
      return const Icon(Icons.error_outline, color: Colors.white, size: 16);
    }
    if (isSyncing) {
      return const SizedBox(
        width: 14,
        height: 14,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white,
        ),
      );
    }
    return const Icon(Icons.sync, color: Colors.white, size: 16);
  }

  String _getMessage(
    bool isOffline,
    bool hasError,
    bool isSyncing,
    bool hasPending,
    SyncStatus status,
  ) {
    if (isOffline) {
      if (hasPending) {
        return 'Sin conexión - ${status.pendingCount} cambio(s) pendiente(s)';
      }
      return 'Sin conexión - Modo offline';
    }
    if (hasError) {
      return status.errorMessage ?? 'Error de sincronización';
    }
    if (isSyncing) {
      if (status.progress != null) {
        final percent = (status.progress! * 100).toInt();
        return 'Sincronizando... $percent%';
      }
      return 'Sincronizando...';
    }
    if (hasPending) {
      return '${status.pendingCount} cambio(s) pendiente(s)';
    }
    return '';
  }
}

class _SyncButton extends StatelessWidget {
  final WidgetRef ref;

  const _SyncButton({required this.ref});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => ref.read(syncControlProvider.notifier).syncNow(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'Sincronizar',
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Widget compacto para mostrar estado de sync en app bar o similar
class SyncStatusIndicator extends ConsumerWidget {
  final double size;

  const SyncStatusIndicator({super.key, this.size = 20});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncStatus = ref.watch(syncStatusProvider);
    final connectivityStatus = ref.watch(connectivityNotifierProvider);
    
    final isOffline = connectivityStatus == ConnectionStatus.offline;

    if (syncStatus.isSyncing) {
      return SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }

    if (isOffline) {
      return Icon(
        Icons.cloud_off,
        size: size,
        color: Colors.orange,
      );
    }

    if (syncStatus.hasError) {
      return Icon(
        Icons.sync_problem,
        size: size,
        color: Colors.red,
      );
    }

    if (syncStatus.hasPendingChanges) {
      return Badge(
        label: Text('${syncStatus.pendingCount}'),
        child: Icon(
          Icons.sync,
          size: size,
          color: Colors.amber,
        ),
      );
    }

    return Icon(
      Icons.cloud_done,
      size: size,
      color: Colors.green,
    );
  }
}
