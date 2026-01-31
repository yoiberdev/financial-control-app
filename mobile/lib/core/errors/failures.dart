import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// Representa errores de dominio en la aplicación.
/// Usar en capas de dominio y presentación.
@freezed
sealed class Failure with _$Failure {
  /// Error de red (sin conexión, timeout)
  const factory Failure.network({
    @Default('Sin conexión a internet') String message,
  }) = NetworkFailure;

  /// Error del servidor (500, 502, etc)
  const factory Failure.server({
    required String message,
    int? statusCode,
  }) = ServerFailure;

  /// Error de caché/storage local
  const factory Failure.cache({
    @Default('Error al acceder a datos locales') String message,
  }) = CacheFailure;

  /// Error de validación de datos
  const factory Failure.validation({
    required String message,
    Map<String, String>? fieldErrors,
  }) = ValidationFailure;

  /// Recurso no encontrado
  const factory Failure.notFound({
    @Default('Recurso no encontrado') String message,
  }) = NotFoundFailure;

  /// No autorizado
  const factory Failure.unauthorized({
    @Default('No autorizado') String message,
  }) = UnauthorizedFailure;

  /// Error desconocido
  const factory Failure.unexpected({
    @Default('Error inesperado') String message,
    Object? error,
    StackTrace? stackTrace,
  }) = UnexpectedFailure;
}

/// Extensiones útiles para Failure
extension FailureX on Failure {
  /// Mensaje para mostrar al usuario
  String get displayMessage => when(
        network: (msg) => msg,
        server: (msg, _) => msg,
        cache: (msg) => msg,
        validation: (msg, _) => msg,
        notFound: (msg) => msg,
        unauthorized: (msg) => msg,
        unexpected: (msg, _, __) => msg,
      );

  /// Es un error de red?
  bool get isNetworkError => this is NetworkFailure;

  /// Es un error de servidor?
  bool get isServerError => this is ServerFailure;

  /// Se debería reintentar?
  bool get shouldRetry => isNetworkError || isServerError;

  /// Es un error de validación?
  bool get isValidationError => this is ValidationFailure;

  /// Código de estado HTTP si aplica
  int? get statusCode => maybeWhen(
        server: (_, code) => code,
        orElse: () => null,
      );
}
