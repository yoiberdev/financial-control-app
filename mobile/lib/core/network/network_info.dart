import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Interface para verificar conectividad de red
abstract class NetworkInfo {
  /// Verifica si hay conexión a internet
  Future<bool> get isConnected;

  /// Stream de cambios de conectividad
  Stream<bool> get onConnectivityChanged;
}

/// Implementación de NetworkInfo usando connectivity_plus
class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity;

  NetworkInfoImpl([Connectivity? connectivity])
      : _connectivity = connectivity ?? Connectivity();

  @override
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return _isConnected(result);
  }

  @override
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map(_isConnected);
  }

  bool _isConnected(List<ConnectivityResult> results) {
    // Si hay al menos una conexión que no sea "none", estamos conectados
    return results.any((result) => result != ConnectivityResult.none);
  }
}

/// Estado de conexión para la UI
enum ConnectionStatus {
  online,
  offline,
  unknown,
}

extension ConnectionStatusX on ConnectionStatus {
  bool get isOnline => this == ConnectionStatus.online;
  bool get isOffline => this == ConnectionStatus.offline;
}
