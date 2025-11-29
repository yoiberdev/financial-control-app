import '../../../core/api/api_client.dart';
import '../../../shared/models/budget_model.dart';

class BudgetsRepository {
  final ApiClient _apiClient;

  BudgetsRepository(this._apiClient);

  Future<List<Budget>> getBudgets() async {
    final response = await _apiClient.get('/budgets');
    final List<dynamic> data = response['data'];
    return data.map((json) => Budget.fromJson(json)).toList();
  }

  Future<Budget> createBudget({
    required String category,
    required double amount,
    String period = 'MONTHLY',
  }) async {
    final response = await _apiClient.post('/budgets', {
      'category': category,
      'amount': amount,
      'period': period,
    });
    return Budget.fromJson(response['data']);
  }

  Future<void> deleteBudget(String id) async {
    await _apiClient.delete('/budgets/$id');
  }

  Future<Budget> updateBudget(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.patch('/budgets/$id', data);
    return Budget.fromJson(response['data']);
  }
}
