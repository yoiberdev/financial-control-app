/// Endpoints de la API
abstract class ApiEndpoints {
  // Base URL - cambiar según ambiente
  static const String baseUrl = 'http://localhost:3000';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';

  // Transactions (unified endpoint with 'type' field)
  static const String transactions = '/transactions';
  static String transaction(String id) => '/transactions/$id';
  static String stopRecurrence(String id) => '/transactions/$id/stop-recurrence';
  static const String recurringTransactions = '/transactions/recurring';

  // @deprecated - Use transactions instead
  static const String expenses = '/transactions';
  static const String incomes = '/transactions';
  static String expense(String id) => '/transactions/$id';
  static String income(String id) => '/transactions/$id';
  static String stopExpenseRecurrence(String id) => '/transactions/$id/stop-recurrence';
  static String stopIncomeRecurrence(String id) => '/transactions/$id/stop-recurrence';

  // Categories
  static const String categories = '/categories';
  static String category(String id) => '/categories/$id';

  // Budgets
  static const String budgets = '/budgets';
  static String budget(String id) => '/budgets/$id';

  // Savings/Goals
  static const String savings = '/savings';
  static String saving(String id) => '/savings/$id';
  static String depositToSaving(String id) => '/savings/$id/deposit';
  static String withdrawFromSaving(String id) => '/savings/$id/withdraw';

  // Goals (aliases para savings)
  static const String goals = '/savings';
  static String goal(String id) => '/savings/$id';
  static String goalDeposit(String id) => '/savings/$id/deposit';
  static String goalWithdraw(String id) => '/savings/$id/withdraw';

  // Projections
  static const String projections = '/projections';

  // Sync
  static const String sync = '/sync';
  static const String syncTransactions = '/sync/transactions';
  static const String syncGoals = '/sync/savings';
  static const String syncBudgets = '/sync/budgets';
}

/// Configuración de timeouts
abstract class ApiConfig {
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 10);
}
