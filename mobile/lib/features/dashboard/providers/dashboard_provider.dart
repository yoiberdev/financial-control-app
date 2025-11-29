import 'package:flutter/material.dart';
import '../../expenses/repositories/expenses_repository.dart';
import '../../incomes/repositories/incomes_repository.dart';
import '../../../shared/models/expense_model.dart';
import '../../../shared/models/income_model.dart';
import '../../../shared/models/transaction.dart';
import '../../../shared/models/category_model.dart';
import '../../../shared/models/budget_model.dart';
import '../../../shared/models/saving_goal_model.dart';
import '../../categories/repositories/categories_repository.dart';
import '../../budgets/repositories/budgets_repository.dart';
import '../../savings/repositories/savings_repository.dart';

class DashboardProvider with ChangeNotifier {
  final ExpensesRepository _expensesRepository;
  final IncomesRepository _incomesRepository;
  final CategoriesRepository _categoriesRepository;
  final BudgetsRepository _budgetsRepository;
  final SavingsRepository _savingsRepository;

  List<Expense> _expenses = [];
  List<Income> _incomes = [];
  List<Category> _categories = [];
  List<Budget> _budgets = [];
  List<SavingGoal> _savings = [];
  DateTime _selectedDate = DateTime.now();
  
  bool _isLoading = false;
  String? _error;

  DashboardProvider(
    this._expensesRepository,
    this._incomesRepository,
    this._categoriesRepository,
    this._budgetsRepository,
    this._savingsRepository,
  );

  List<Expense> get expenses => _expenses;
  List<Income> get incomes => _incomes;
  List<Category> get categories => _categories;
  List<Budget> get budgets => _budgets;
  List<SavingGoal> get savings => _savings;
  DateTime get selectedDate => _selectedDate;
  
  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  Future<Category> createCategory(Map<String, dynamic> data) async {
    final category = await _categoriesRepository.createCategory(data);
    await loadData();
    return category;
  }

  Future<void> removeCategory(String id) async {
    await _categoriesRepository.deleteCategory(id);
    await loadData();
  }
  
  List<Expense> get filteredExpenses {
    return _expenses.where((expense) {
      return expense.date.month == _selectedDate.month &&
          expense.date.year == _selectedDate.year;
    }).toList();
  }
  
  List<Income> get filteredIncomes {
    return _incomes.where((income) {
      return income.date.month == _selectedDate.month &&
          income.date.year == _selectedDate.year;
    }).toList();
  }
  
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get totalExpenses => filteredExpenses.fold(0, (sum, item) => sum + item.amount);
  double get totalIncomes => filteredIncomes.fold(0, (sum, item) => sum + item.amount);
  double get balance => totalIncomes - totalExpenses;
  
  List<Expense> get recurringExpenses => _expenses.where((e) => e.isRecurring).toList();
  List<Income> get recurringIncomes => _incomes.where((i) => i.isRecurring).toList();

  List<Transaction> get recentTransactions {
    final List<Transaction> all = [..._expenses, ..._incomes];
    all.sort((a, b) => b.date.compareTo(a.date));
    return all.take(5).toList();
  }

  Future<void> loadData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _expensesRepository.getExpenses(),
        _incomesRepository.getIncomes(),
        _categoriesRepository.getCategories(),
        _budgetsRepository.getBudgets(),
        _savingsRepository.getSavings(),
      ]);

      _expenses = results[0] as List<Expense>;
      _incomes = results[1] as List<Income>;
      _categories = results[2] as List<Category>;
      _budgets = results[3] as List<Budget>;
      _savings = results[4] as List<SavingGoal>;
    } catch (e) {
      _error = e.toString();
      print("Error loading dashboard data: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addExpense(Map<String, dynamic> data) async {
    try {
      await _expensesRepository.createExpense(data);
      await loadData(); // Reload to update totals and lists
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> addIncome(Map<String, dynamic> data) async {
    try {
      await _incomesRepository.createIncome(data);
      await loadData();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<List<Expense>> getRecurringExpenses() async {
    return await _expensesRepository.getRecurringExpenses();
  }

  Future<List<Income>> getRecurringIncomes() async {
    return await _incomesRepository.getRecurringIncomes();
  }

  Future<void> stopRecurringExpense(String id) async {
    await _expensesRepository.stopRecurringExpense(id);
    await loadData();
  }

  Future<void> stopRecurringIncome(String id) async {
    await _incomesRepository.stopRecurringIncome(id);
    await loadData();
  }

  Future<void> removeExpense(String id) async {
    try {
      await _expensesRepository.deleteExpense(id);
      await loadData();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeIncome(String id) async {
    try {
      await _incomesRepository.deleteIncome(id);
      await loadData();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> createBudget({
    required String category,
    required double amount,
    String period = 'MONTHLY',
  }) async {
    try {
      await _budgetsRepository.createBudget(
        category: category,
        amount: amount,
        period: period,
      );
      await loadData();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeBudget(String id) async {
    try {
      await _budgetsRepository.deleteBudget(id);
      await loadData();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateSaving(String id, Map<String, dynamic> data) async {
    try {
      await _savingsRepository.updateSavingGoal(id, data);
      await loadData();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> createSavingGoal({
    required String title,
    required double targetAmount,
    DateTime? deadline,
  }) async {
    try {
      await _savingsRepository.createSavingGoal({
        'title': title,
        'targetAmount': targetAmount,
        'deadline': deadline?.toIso8601String(),
      });
      await loadData();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeSaving(String id) async {
    try {
      await _savingsRepository.deleteSavingGoal(id);
      await loadData();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
