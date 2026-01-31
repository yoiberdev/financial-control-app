import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_datasource.dart';
import '../datasources/category_remote_datasource.dart';

/// Implementación del repositorio de categorías
/// 
/// Sigue el patrón offline-first:
/// 1. Lee primero de local
/// 2. Sincroniza con remoto cuando hay conexión
/// 3. Actualiza local con datos remotos
class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryLocalDataSource localDataSource;
  final CategoryRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  CategoryRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Category>>> getCategories({
    CategoryType? type,
    bool includeInactive = false,
  }) async {
    try {
      // Primero obtener de local
      final localCategories = await localDataSource.getCategories(
        type: type,
        includeInactive: includeInactive,
      );

      // Si hay conexión, sincronizar con remoto
      if (await networkInfo.isConnected) {
        try {
          final remoteCategories = await remoteDataSource.getCategories();
          await localDataSource.saveCategories(remoteCategories);
          
          // Retornar datos frescos
          final updated = await localDataSource.getCategories(
            type: type,
            includeInactive: includeInactive,
          );
          return Right(updated);
        } catch (_) {
          // Si falla remoto, usar local
          return Right(localCategories);
        }
      }

      return Right(localCategories);
    } catch (e) {
      return Left(CacheFailure(message: 'Error al obtener categorías: $e'));
    }
  }

  @override
  Future<Either<Failure, Category?>> getCategoryById(String id) async {
    try {
      final category = await localDataSource.getCategoryById(id);
      return Right(category);
    } catch (e) {
      return Left(CacheFailure(message: 'Error al buscar categoría: $e'));
    }
  }

  @override
  Future<Either<Failure, Category?>> getCategoryByName(String name) async {
    try {
      final category = await localDataSource.getCategoryByName(name);
      return Right(category);
    } catch (e) {
      return Left(CacheFailure(message: 'Error al buscar categoría: $e'));
    }
  }

  @override
  Future<Either<Failure, Category>> createCategory(Category category) async {
    try {
      // Guardar localmente primero
      final saved = await localDataSource.saveCategory(category);

      // Si hay conexión, sincronizar
      if (await networkInfo.isConnected) {
        try {
          final remote = await remoteDataSource.createCategory(category);
          await localDataSource.saveCategory(remote);
          await localDataSource.markAsSynced([remote.id]);
          return Right(remote);
        } on DioException catch (e) {
          // Si es error de servidor, retornar falla
          if (e.response?.statusCode != null && e.response!.statusCode! >= 400) {
            return Left(ServerFailure(
              message: e.response?.data?['message'] ?? 'Error al crear categoría',
            ));
          }
        }
      }

      return Right(saved);
    } catch (e) {
      return Left(CacheFailure(message: 'Error al crear categoría: $e'));
    }
  }

  @override
  Future<Either<Failure, Category>> updateCategory(Category category) async {
    try {
      // Actualizar localmente primero
      final updated = category.copyWith(updatedAt: DateTime.now());
      await localDataSource.saveCategory(updated);

      // Si hay conexión, sincronizar
      if (await networkInfo.isConnected) {
        try {
          final remote = await remoteDataSource.updateCategory(updated);
          await localDataSource.saveCategory(remote);
          await localDataSource.markAsSynced([remote.id]);
          return Right(remote);
        } on DioException catch (e) {
          if (e.response?.statusCode == 404) {
            return Left(NotFoundFailure(message: 'Categoría no encontrada'));
          }
        }
      }

      return Right(updated);
    } catch (e) {
      return Left(CacheFailure(message: 'Error al actualizar categoría: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(String id) async {
    try {
      // Verificar si la categoría existe
      final existing = await localDataSource.getCategoryById(id);
      if (existing == null) {
        return const Left(NotFoundFailure(message: 'Categoría no encontrada'));
      }

      // No permitir eliminar categorías por defecto
      if (existing.isDefault) {
        return const Left(ValidationFailure(
          message: 'No se puede eliminar una categoría por defecto',
        ));
      }

      // Eliminar localmente
      await localDataSource.deleteCategory(id);

      // Si hay conexión, eliminar en remoto
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.deleteCategory(id);
        } catch (_) {
          // Ignorar errores remotos en delete
        }
      }

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: 'Error al eliminar categoría: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Category>>> getDefaultCategories() async {
    try {
      final categories = await localDataSource.getCategories();
      final defaults = categories.where((c) => c.isDefault).toList();
      return Right(defaults);
    } catch (e) {
      return Left(CacheFailure(message: 'Error al obtener categorías: $e'));
    }
  }

  @override
  Stream<Either<Failure, List<Category>>> watchCategories({
    CategoryType? type,
  }) async* {
    yield* localDataSource.watchCategories(type: type).map(
          (categories) => Right<Failure, List<Category>>(categories),
        );
  }

  /// Sincroniza categorías pendientes con el servidor
  Future<Either<Failure, int>> syncPending() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'Sin conexión'));
    }

    try {
      final unsynced = await localDataSource.getUnsyncedCategories();
      if (unsynced.isEmpty) {
        return const Right(0);
      }

      final synced = await remoteDataSource.syncCategories(unsynced);
      await localDataSource.markAsSynced(synced.map((c) => c.id).toList());

      return Right(synced.length);
    } catch (e) {
      return Left(ServerFailure(message: 'Error de sincronización: $e'));
    }
  }
}
