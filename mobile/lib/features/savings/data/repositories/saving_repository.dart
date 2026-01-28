import 'package:financial_control/core/api/api_client.dart';
import 'package:financial_control/core/constants/api_endpoints.dart';
import '../models/saving_model.dart';

class SavingRepository {
  final ApiClient _apiClient;

  SavingRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<SavingGoal>> getAll() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.savings);
      final data = response.data['data'] as List;
      return data.map((e) => SavingGoal.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Error al obtener metas de ahorro: $e');
    }
  }

  Future<SavingGoal> create(CreateSavingGoalDto dto) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.savings,
        data: dto.toJson(),
      );
      return SavingGoal.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al crear meta de ahorro: $e');
    }
  }

  Future<SavingGoal> update(String id, UpdateSavingGoalDto dto) async {
    try {
      final response = await _apiClient.patch(
        ApiEndpoints.saving(id),
        data: dto.toJson(),
      );
      return SavingGoal.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al actualizar meta de ahorro: $e');
    }
  }

  Future<void> delete(String id) async {
    try {
      await _apiClient.delete(ApiEndpoints.saving(id));
    } catch (e) {
      throw Exception('Error al eliminar meta de ahorro: $e');
    }
  }
}
