import '../../../core/api/api_client.dart';
import '../../../shared/models/category_model.dart';

class CategoriesRepository {
  final ApiClient _apiClient;

  CategoriesRepository(this._apiClient);

  Future<List<Category>> getCategories() async {
    final response = await _apiClient.get('/categories');
    final List<dynamic> data = response['data'];
    return data.map((json) => Category.fromJson(json)).toList();
  }

  Future<Category> createCategory(Map<String, dynamic> data) async {
    final response = await _apiClient.post('/categories', data);
    return Category.fromJson(response['data']);
  }

  Future<Category> updateCategory(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.patch('/categories/$id', data);
    return Category.fromJson(response['data']);
  }

  Future<void> deleteCategory(String id) async {
    await _apiClient.delete('/categories/$id');
  }
}
