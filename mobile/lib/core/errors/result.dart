import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'failures.dart';
import 'exceptions.dart';

/// Type alias para resultados que pueden fallar
typedef Result<T> = Either<Failure, T>;

/// Extensiones útiles para Result
extension ResultX<T> on Result<T> {
  /// Ejecuta callback si es éxito
  void onSuccess(void Function(T data) callback) {
    fold((_) {}, callback);
  }

  /// Ejecuta callback si es error
  void onFailure(void Function(Failure failure) callback) {
    fold(callback, (_) {});
  }

  /// Obtiene valor o lanza excepción
  T getOrThrow() {
    return fold(
      (failure) => throw Exception(failure.displayMessage),
      (data) => data,
    );
  }

  /// Obtiene valor o devuelve default
  T getOrElse(T defaultValue) {
    return fold((_) => defaultValue, (data) => data);
  }

  /// Obtiene valor o null
  T? getOrNull() {
    return fold((_) => null, (data) => data);
  }

  /// Convierte a AsyncValue para Riverpod
  AsyncValue<T> toAsyncValue() {
    return fold(
      (failure) => AsyncValue.error(failure, StackTrace.current),
      (data) => AsyncValue.data(data),
    );
  }

  /// Es éxito?
  bool get isSuccess => isRight();

  /// Es error?
  bool get isFailure => isLeft();

  /// Obtiene el failure si existe
  Failure? get failureOrNull => fold((f) => f, (_) => null);
}

/// Helper para ejecutar código que puede fallar
Future<Result<T>> runCatching<T>(Future<T> Function() action) async {
  try {
    final result = await action();
    return Right(result);
  } on ServerException catch (e) {
    return Left(Failure.server(
      message: e.message,
      statusCode: e.statusCode,
    ));
  } on CacheException catch (e) {
    return Left(Failure.cache(message: e.message));
  } on NetworkException catch (e) {
    return Left(Failure.network(message: e.message));
  } on ValidationException catch (e) {
    return Left(Failure.validation(
      message: e.message,
      fieldErrors: e.fieldErrors,
    ));
  } on NotFoundException catch (e) {
    return Left(Failure.notFound(message: e.message));
  } catch (e, stackTrace) {
    return Left(Failure.unexpected(
      error: e,
      stackTrace: stackTrace,
    ));
  }
}

/// Helper síncrono para ejecutar código que puede fallar
Result<T> runCatchingSync<T>(T Function() action) {
  try {
    final result = action();
    return Right(result);
  } on ServerException catch (e) {
    return Left(Failure.server(
      message: e.message,
      statusCode: e.statusCode,
    ));
  } on CacheException catch (e) {
    return Left(Failure.cache(message: e.message));
  } on ValidationException catch (e) {
    return Left(Failure.validation(
      message: e.message,
      fieldErrors: e.fieldErrors,
    ));
  } catch (e, stackTrace) {
    return Left(Failure.unexpected(
      error: e,
      stackTrace: stackTrace,
    ));
  }
}

/// Combina múltiples Results en uno solo
Result<List<T>> combineResults<T>(List<Result<T>> results) {
  final values = <T>[];

  for (final result in results) {
    final failure = result.failureOrNull;
    if (failure != null) {
      return Left(failure);
    }
    values.add(result.getOrThrow());
  }

  return Right(values);
}
