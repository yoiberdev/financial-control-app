class ApiEndpoints {
  // Expenses
  static const String expenses = '/expenses';
  static String expense(String id) => '/expenses/$id';
  static const String recurringExpenses = '/expenses/recurring';
  static String stopExpenseRecurrence(String id) => '/expenses/$id/stop-recurrence';
  
  // Incomes
  static const String incomes = '/incomes';
  static String income(String id) => '/incomes/$id';
  static const String recurringIncomes = '/incomes/recurring';
  static String stopIncomeRecurrence(String id) => '/incomes/$id/stop-recurrence';
  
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
