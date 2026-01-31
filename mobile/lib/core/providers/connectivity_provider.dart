import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/network_info.dart';

/// Provider para NetworkInfo (singleton)
final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return NetworkInfoImpl();
});

/// Provider para verificar si hay conexión (async)
final isConnectedProvider = FutureProvider<bool>((ref) async {
  final networkInfo = ref.watch(networkInfoProvider);
  return networkInfo.isConnected;
});

/// Provider para el stream de conectividad
final connectivityStreamProvider = StreamProvider<ConnectionStatus>((ref) {
  final networkInfo = ref.watch(networkInfoProvider);

  return networkInfo.onConnectivityChanged.map(
    (isConnected) => isConnected ? ConnectionStatus.online : ConnectionStatus.offline,
  );
});

/// Notifier para manejar el estado de conectividad de forma reactiva
class ConnectivityNotifier extends StateNotifier<ConnectionStatus> {
  final NetworkInfo _networkInfo;
  StreamSubscription<bool>? _subscription;

  ConnectivityNotifier(this._networkInfo) : super(ConnectionStatus.unknown) {
    _init();
  }

  void _init() {
    // Verificar estado inicial
    _checkConnectivity();

    // Escuchar cambios
    _subscription = _networkInfo.onConnectivityChanged.listen((isConnected) {
      state = isConnected ? ConnectionStatus.online : ConnectionStatus.offline;
    });
  }

  Future<void> _checkConnectivity() async {
    final isConnected = await _networkInfo.isConnected;
    state = isConnected ? ConnectionStatus.online : ConnectionStatus.offline;
  }

  /// Forzar verificación de conectividad
  Future<void> checkConnectivity() async {
    await _checkConnectivity();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// Provider para el notifier de conectividad
final connectivityNotifierProvider =
    StateNotifierProvider<ConnectivityNotifier, ConnectionStatus>((ref) {
  final networkInfo = ref.watch(networkInfoProvider);
  return ConnectivityNotifier(networkInfo);
});
