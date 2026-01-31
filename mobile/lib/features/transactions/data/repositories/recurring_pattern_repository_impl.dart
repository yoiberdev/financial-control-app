import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/recurring_pattern.dart';
import '../../domain/repositories/recurring_pattern_repository.dart';
import '../datasources/recurring_pattern_local_datasource.dart';

/// Implementación del repositorio de patrones recurrentes
/// Solo local (patterns son datos derivados, no necesitan sync remoto)
class RecurringPatternRepositoryImpl implements RecurringPatternRepository {
  final RecurringPatternLocalDataSource _localDataSource;

  const RecurringPatternRepositoryImpl({
    required RecurringPatternLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  @override
  Future<Either<Failure, List<RecurringPattern>>> getPatterns({
    bool includeInactive = false,
    bool includeDismissed = false,
  }) async {
    try {
      final patterns = await _localDataSource.getPatterns(
        includeInactive: includeInactive,
        includeDismissed: includeDismissed,
      );
      return Right(patterns);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, RecurringPattern?>> getPatternById(String id) async {
    try {
      final pattern = await _localDataSource.getPatternById(id);
      return Right(pattern);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, RecurringPattern>> savePattern(
      RecurringPattern pattern) async {
    try {
      final saved = await _localDataSource.savePattern(pattern);
      return Right(saved);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<RecurringPattern>>> savePatterns(
      List<RecurringPattern> patterns) async {
    try {
      final saved = await _localDataSource.savePatterns(patterns);
      return Right(saved);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, RecurringPattern>> updatePattern(
      RecurringPattern pattern) async {
    try {
      final updated = await _localDataSource.updatePattern(pattern);
      return Right(updated);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePattern(String id) async {
    try {
      await _localDataSource.deletePattern(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(Failure.cache(message: e.message));
    } catch (e) {
      return Left(Failure.unexpected(message: e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<RecurringPattern>>> watchPatterns({
    bool includeInactive = false,
    bool includeDismissed = false,
  }) {
    return _localDataSource
        .watchPatterns(
          includeInactive: includeInactive,
          includeDismissed: includeDismissed,
        )
        .map<Either<Failure, List<RecurringPattern>>>(
          (patterns) => Right(patterns),
        )
        .handleError(
      (error) {
        if (error is CacheException) {
          return Left(Failure.cache(message: error.message));
        }
        return Left(Failure.unexpected(message: error.toString()));
      },
    );
  }
}
