/// Excepción base de la aplicación
abstract class AppException implements Exception {
  final String message;
  final dynamic originalError;

  const AppException(this.message, [this.originalError]);

  @override
  String toString() => '$runtimeType: $message';
}

/// Excepción de servidor (errores HTTP)
class ServerException extends AppException {
  final int? statusCode;
  final dynamic response;

  const ServerException({
    required String message,
    this.statusCode,
    this.response,
  }) : super(message);

  factory ServerException.fromStatusCode(int statusCode, [String? message]) {
    final defaultMessage = switch (statusCode) {
      400 => 'Solicitud inválida',
      401 => 'No autorizado',
      403 => 'Acceso denegado',
      404 => 'Recurso no encontrado',
      422 => 'Datos inválidos',
      429 => 'Demasiadas solicitudes',
      500 => 'Error interno del servidor',
      502 => 'Servidor no disponible',
      503 => 'Servicio no disponible',
      _ => 'Error del servidor',
    };

    return ServerException(
      message: message ?? defaultMessage,
      statusCode: statusCode,
    );
  }

  @override
  String toString() => 'ServerException: $message (code: $statusCode)';
}

/// Excepción de caché/almacenamiento local
class CacheException extends AppException {
  const CacheException([String message = 'Error de caché']) : super(message);
}

/// Excepción de red (sin conexión)
class NetworkException extends AppException {
  const NetworkException([String message = 'Sin conexión a internet'])
      : super(message);
}

/// Excepción de validación
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  const ValidationException(
    String message, {
    this.fieldErrors,
  }) : super(message);
}

/// Excepción de parsing/formato de datos
class ParseException extends AppException {
  const ParseException([String message = 'Error al procesar datos'])
      : super(message);
}

/// Excepción de recurso no encontrado
class NotFoundException extends AppException {
  const NotFoundException([String message = 'Recurso no encontrado'])
      : super(message);
}
