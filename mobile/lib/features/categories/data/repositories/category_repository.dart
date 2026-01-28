import 'package:financial_control/core/api/api_client.dart';
import 'package:financial_control/core/constants/api_endpoints.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final ApiClient _apiClient;

  CategoryRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<Category>> getAll() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.categories);
      final data = response.data['data'] as List;
      return data.map((e) => Category.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Error al obtener categorías: $e');
    }
  }

  Future<Category> create(CreateCategoryDto dto) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.categories,
        data: dto.toJson(),
      );
      return Category.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al crear categoría: $e');
    }
  }

  Future<Category> update(String id, UpdateCategoryDto dto) async {
    try {
      final response = await _apiClient.patch(
        ApiEndpoints.category(id),
        data: dto.toJson(),
      );
      return Category.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al actualizar categoría: $e');
    }
  }

  Future<void> delete(String id) async {
    try {
      await _apiClient.delete(ApiEndpoints.category(id));
    } catch (e) {
      throw Exception('Error al eliminar categoría: $e');
    }
  }
}
