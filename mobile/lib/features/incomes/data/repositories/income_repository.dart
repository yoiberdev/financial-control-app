import 'package:financial_control/core/api/api_client.dart';
import 'package:financial_control/core/constants/api_endpoints.dart';
import '../models/income_model.dart';

class IncomeRepository {
  final ApiClient _apiClient;

  IncomeRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<Income>> getAll() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.incomes);
      final data = response.data['data'] as List;
      return data.map((e) => Income.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Error al obtener ingresos: $e');
    }
  }

  Future<List<Income>> getRecurring() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.recurringIncomes);
      final data = response.data['data'] as List;
      return data.map((e) => Income.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Error al obtener ingresos recurrentes: $e');
    }
  }

  Future<Income> create(CreateIncomeDto dto) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.incomes,
        data: dto.toJson(),
      );
      return Income.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al crear ingreso: $e');
    }
  }

  Future<Income> update(String id, UpdateIncomeDto dto) async {
    try {
      final response = await _apiClient.patch(
        ApiEndpoints.income(id),
        data: dto.toJson(),
      );
      return Income.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al actualizar ingreso: $e');
    }
  }

  Future<void> delete(String id) async {
    try {
      await _apiClient.delete(ApiEndpoints.income(id));
    } catch (e) {
      throw Exception('Error al eliminar ingreso: $e');
    }
  }

  Future<Income> stopRecurrence(String id) async {
    try {
      final response = await _apiClient.patch(
        ApiEndpoints.stopIncomeRecurrence(id),
      );
      return Income.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al detener recurrencia: $e');
    }
  }
}
