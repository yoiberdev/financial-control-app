class ApiEndpoints {
  // Transactions (unified endpoint with 'type' field: 'expense' | 'income')
  static const String transactions = '/transactions';
  static String transaction(String id) => '/transactions/$id';
  static const String recurringTransactions = '/transactions/recurring';
  static String stopRecurrence(String id) => '/transactions/$id/stop-recurrence';
  
  // @deprecated - Use transactions endpoint instead
  static const String expenses = '/transactions';
  static String expense(String id) => '/transactions/$id';
  static const String recurringExpenses = '/transactions/recurring';
  static String stopExpenseRecurrence(String id) => '/transactions/$id/stop-recurrence';
  
  // @deprecated - Use transactions endpoint instead
  static const String incomes = '/transactions';
  static String income(String id) => '/transactions/$id';
  static const String recurringIncomes = '/transactions/recurring';
  static String stopIncomeRecurrence(String id) => '/transactions/$id/stop-recurrence';
  
  // Budgets
  static const String budgets = '/budgets';
  static String budget(String id) => '/budgets/$id';
  
  // Savings
  static const String savings = '/savings';
  static String saving(String id) => '/savings/$id';
  
  // Categories
  static const String categories = '/categories';
  static String category(String id) => '/categories/$id';
}
