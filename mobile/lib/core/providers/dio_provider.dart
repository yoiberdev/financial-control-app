import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_endpoints.dart';
import '../api/api_interceptors.dart';

/// Provider para la instancia de Dio configurada (singleton)
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      sendTimeout: ApiConfig.sendTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // Crear AuthInterceptor primero para poder referenciarlo
  final authInterceptor = AuthInterceptor();

  // Agregar interceptores
  dio.interceptors.addAll([
    // Auth interceptor (para tokens)
    authInterceptor,

    // Logging en debug
    LoggingInterceptor(
      logRequestBody: true,
      logResponseBody: true,
    ),

    // Manejo de errores
    ErrorInterceptor(),

    // Retry automático
    RetryInterceptor(dio: dio, maxRetries: 2),
  ]);

  return dio;
});

/// Provider para el AuthInterceptor (para manejar tokens)
final authInterceptorProvider = Provider<AuthInterceptor>((ref) {
  final dio = ref.watch(dioProvider);

  // Buscar el AuthInterceptor en los interceptores del Dio
  return dio.interceptors.whereType<AuthInterceptor>().first;
});
