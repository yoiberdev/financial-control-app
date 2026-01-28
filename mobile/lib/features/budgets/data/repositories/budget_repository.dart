import 'package:financial_control/core/api/api_client.dart';
import 'package:financial_control/core/constants/api_endpoints.dart';
import '../models/budget_model.dart';

class BudgetRepository {
  final ApiClient _apiClient;

  BudgetRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<Budget>> getAll() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.budgets);
      final data = response.data['data'] as List;
      return data.map((e) => Budget.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Error al obtener presupuestos: $e');
    }
  }

  Future<Budget> create(CreateBudgetDto dto) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.budgets,
        data: dto.toJson(),
      );
      return Budget.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al crear presupuesto: $e');
    }
  }

  Future<Budget> update(String id, UpdateBudgetDto dto) async {
    try {
      final response = await _apiClient.patch(
        ApiEndpoints.budget(id),
        data: dto.toJson(),
      );
      return Budget.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al actualizar presupuesto: $e');
    }
  }

  Future<void> delete(String id) async {
    try {
      await _apiClient.delete(ApiEndpoints.budget(id));
    } catch (e) {
      throw Exception('Error al eliminar presupuesto: $e');
    }
  }
}
