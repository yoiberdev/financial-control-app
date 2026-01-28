import 'package:financial_control/core/api/api_client.dart';
import 'package:financial_control/core/constants/api_endpoints.dart';
import '../models/expense_model.dart';

class ExpenseRepository {
  final ApiClient _apiClient;

  ExpenseRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<Expense>> getAll() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.expenses);
      final data = response.data['data'] as List;
      return data.map((e) => Expense.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Error al obtener gastos: $e');
    }
  }

  Future<List<Expense>> getRecurring() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.recurringExpenses);
      final data = response.data['data'] as List;
      return data.map((e) => Expense.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Error al obtener gastos recurrentes: $e');
    }
  }

  Future<Expense> create(CreateExpenseDto dto) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.expenses,
        data: dto.toJson(),
      );
      return Expense.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al crear gasto: $e');
    }
  }

  Future<Expense> update(String id, UpdateExpenseDto dto) async {
    try {
      final response = await _apiClient.patch(
        ApiEndpoints.expense(id),
        data: dto.toJson(),
      );
      return Expense.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al actualizar gasto: $e');
    }
  }

  Future<void> delete(String id) async {
    try {
      await _apiClient.delete(ApiEndpoints.expense(id));
    } catch (e) {
      throw Exception('Error al eliminar gasto: $e');
    }
  }

  Future<Expense> stopRecurrence(String id) async {
    try {
      final response = await _apiClient.patch(
        ApiEndpoints.stopExpenseRecurrence(id),
      );
      return Expense.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Error al detener recurrencia: $e');
    }
  }
}
