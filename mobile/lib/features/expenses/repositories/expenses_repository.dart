import '../../../core/api/api_client.dart';
import '../../../shared/models/expense_model.dart';

class ExpensesRepository {
  final ApiClient _apiClient;

  ExpensesRepository(this._apiClient);

  Future<List<Expense>> getExpenses() async {
    final response = await _apiClient.get('/expenses');
    final List<dynamic> data = response['data'];
    return data.map((json) => Expense.fromJson(json)).toList();
  }

  Future<Expense> createExpense(Map<String, dynamic> data) async {
    final response = await _apiClient.post('/expenses', data);
    return Expense.fromJson(response['data']);
  }

  Future<void> deleteExpense(String id) async {
    await _apiClient.delete('/expenses/$id');
  }

  Future<Expense> updateExpense(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.patch('/expenses/$id', data);
    return Expense.fromJson(response['data']);
  }

  Future<List<Expense>> getRecurringExpenses() async {
    final response = await _apiClient.get('/expenses/recurring');
    final List<dynamic> data = response['data'];
    return data.map((json) => Expense.fromJson(json)).toList();
  }

  Future<Expense> stopRecurringExpense(String id) async {
    final response = await _apiClient.patch('/expenses/$id/stop-recurring', {});
    return Expense.fromJson(response['data']);
  }
}
