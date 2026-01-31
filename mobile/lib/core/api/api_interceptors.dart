import 'dart:developer' as developer;
import 'package:dio/dio.dart';

/// Interceptor para logging de requests/responses
class LoggingInterceptor extends Interceptor {
  final bool logRequestBody;
  final bool logResponseBody;

  LoggingInterceptor({
    this.logRequestBody = true,
    this.logResponseBody = true,
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log(
      '→ ${options.method} ${options.uri}',
      name: 'API',
    );

    if (logRequestBody && options.data != null) {
      developer.log(
        '  Body: ${options.data}',
        name: 'API',
      );
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    developer.log(
      '← ${response.statusCode} ${response.requestOptions.uri}',
      name: 'API',
    );

    if (logResponseBody && response.data != null) {
      final data = response.data.toString();
      if (data.length > 500) {
        developer.log(
          '  Response: ${data.substring(0, 500)}...',
          name: 'API',
        );
      } else {
        developer.log(
          '  Response: $data',
          name: 'API',
        );
      }
    }

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      '✕ ${err.requestOptions.method} ${err.requestOptions.uri}',
      name: 'API',
      error: err.message,
    );

    if (err.response != null) {
      developer.log(
        '  Status: ${err.response?.statusCode}',
        name: 'API',
      );
      developer.log(
        '  Response: ${err.response?.data}',
        name: 'API',
      );
    }

    handler.next(err);
  }
}

/// Interceptor para manejo de errores
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Transformar errores de red en errores más descriptivos
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      handler.next(
        DioException(
          requestOptions: err.requestOptions,
          type: err.type,
          message: 'Tiempo de conexión agotado',
          error: err.error,
          response: err.response,
        ),
      );
      return;
    }

    if (err.type == DioExceptionType.connectionError) {
      handler.next(
        DioException(
          requestOptions: err.requestOptions,
          type: err.type,
          message: 'Sin conexión a internet',
          error: err.error,
          response: err.response,
        ),
      );
      return;
    }

    handler.next(err);
  }
}

/// Interceptor para retry automático
class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;
  final Duration retryDelay;

  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.retryDelay = const Duration(seconds: 1),
  });

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final retryCount = err.requestOptions.extra['retryCount'] ?? 0;

    // Solo reintentar en errores de red, no en errores de servidor
    final shouldRetry = retryCount < maxRetries &&
        (err.type == DioExceptionType.connectionTimeout ||
            err.type == DioExceptionType.connectionError ||
            err.response?.statusCode == 503);

    if (shouldRetry) {
      await Future.delayed(retryDelay * (retryCount + 1));

      developer.log(
        '↻ Retry ${retryCount + 1}/$maxRetries: ${err.requestOptions.uri}',
        name: 'API',
      );

      try {
        err.requestOptions.extra['retryCount'] = retryCount + 1;
        final response = await dio.fetch(err.requestOptions);
        handler.resolve(response);
        return;
      } catch (e) {
        // Si el retry también falla, continuar con el error
      }
    }

    handler.next(err);
  }
}

/// Interceptor para autenticación (placeholder)
class AuthInterceptor extends Interceptor {
  String? _accessToken;

  void setToken(String? token) {
    _accessToken = token;
  }

  void clearToken() {
    _accessToken = null;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_accessToken != null) {
      options.headers['Authorization'] = 'Bearer $_accessToken';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Si recibimos 401, podríamos intentar refresh token
    if (err.response?.statusCode == 401) {
      // TODO: Implementar refresh token logic
      clearToken();
    }
    handler.next(err);
  }
}
