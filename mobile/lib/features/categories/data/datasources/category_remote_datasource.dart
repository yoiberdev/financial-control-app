import 'package:dio/dio.dart';

import '../../../../core/api/api_endpoints.dart';
import '../../domain/entities/category.dart';
import '../models/category_models.dart';

/// Data source remoto para categorías
abstract class CategoryRemoteDataSource {
  /// Obtiene todas las categorías del servidor
  Future<List<Category>> getCategories();

  /// Crea una categoría en el servidor
  Future<Category> createCategory(Category category);

  /// Actualiza una categoría en el servidor
  Future<Category> updateCategory(Category category);

  /// Elimina una categoría del servidor
  Future<void> deleteCategory(String id);

  /// Sincroniza categorías locales con el servidor
  Future<List<Category>> syncCategories(List<Category> localCategories);
}

/// Implementación de CategoryRemoteDataSource
class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final Dio _dio;

  CategoryRemoteDataSourceImpl(this._dio);

  @override
  Future<List<Category>> getCategories() async {
    try {
      final response = await _dio.get(ApiEndpoints.categories);
      final data = response.data['data'] as List? ?? [];
      return data.map((e) => CategoryDto.fromJson(e).toEntity()).toList();
    } on DioException {
      rethrow;
    } catch (e) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.categories),
        message: 'Error al parsear categorías: $e',
      );
    }
  }

  @override
  Future<Category> createCategory(Category category) async {
    try {
      final dto = CategoryDto.fromEntity(category);
      final response = await _dio.post(
        ApiEndpoints.categories,
        data: dto.toJson(),
      );
      return CategoryDto.fromJson(response.data['data']).toEntity();
    } on DioException {
      rethrow;
    }
  }

  @override
  Future<Category> updateCategory(Category category) async {
    try {
      final dto = CategoryDto.fromEntity(category);
      final response = await _dio.patch(
        ApiEndpoints.category(category.id),
        data: dto.toJson(),
      );
      return CategoryDto.fromJson(response.data['data']).toEntity();
    } on DioException {
      rethrow;
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    try {
      await _dio.delete(ApiEndpoints.category(id));
    } on DioException {
      rethrow;
    }
  }

  @override
  Future<List<Category>> syncCategories(List<Category> localCategories) async {
    // Por ahora, simplemente envía las categorías no sincronizadas
    // En una implementación más robusta, se compararían timestamps
    final synced = <Category>[];

    for (final category in localCategories) {
      try {
        // Intentar crear o actualizar
        final result = await _dio.post(
          '${ApiEndpoints.categories}/sync',
          data: CategoryDto.fromEntity(category).toJson(),
        );
        synced.add(CategoryDto.fromJson(result.data['data']).toEntity());
      } catch (_) {
        // Si falla, intentar crear normalmente
        try {
          final created = await createCategory(category);
          synced.add(created);
        } catch (_) {
          // Ignorar errores individuales durante sync
        }
      }
    }

    return synced;
  }
}
