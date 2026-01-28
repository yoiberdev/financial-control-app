import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:financial_control/shared/providers/app_providers.dart';
import 'package:financial_control/shared/widgets/date_filter.dart';
import 'package:financial_control/shared/widgets/loading_widget.dart';
import 'package:financial_control/features/expenses/presentation/providers/expense_provider.dart';
import 'package:financial_control/features/expenses/presentation/widgets/expense_form.dart';
import 'package:financial_control/features/expenses/presentation/widgets/expense_list.dart';
import 'package:financial_control/features/expenses/presentation/screens/recurring_manager_screen.dart';
import 'package:financial_control/features/incomes/presentation/providers/income_provider.dart';
import 'package:financial_control/features/incomes/presentation/widgets/income_form.dart';
import 'package:financial_control/features/incomes/presentation/widgets/income_list.dart';
import 'package:financial_control/features/budgets/presentation/providers/budget_provider.dart';
import 'package:financial_control/features/budgets/presentation/widgets/budget_form.dart';
import 'package:financial_control/features/budgets/presentation/widgets/budget_list.dart';
import 'package:financial_control/features/savings/presentation/providers/saving_provider.dart';
import 'package:financial_control/features/savings/presentation/widgets/saving_goal_form.dart';
import 'package:financial_control/features/savings/presentation/widgets/saving_goal_list.dart';
import 'package:financial_control/features/categories/presentation/screens/category_manager.dart';
import 'package:financial_control/features/dashboard/presentation/widgets/dashboard_widget.dart';
import 'package:financial_control/features/projections/presentation/screens/projections_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedDateProvider);
    final expensesAsync = ref.watch(expensesProvider);
    final recurringExpenses = ref.watch(recurringExpensesProvider);
    final incomesAsync = ref.watch(incomesProvider);
    final recurringIncomes = ref.watch(recurringIncomesProvider);
    final budgetsAsync = ref.watch(budgetsProvider);
    final savingsAsync = ref.watch(savingsProvider);

    // Filtrar por fecha
    final filteredExpenses = ref.watch(filteredExpensesProvider(selectedDate));
    final filteredIncomes = ref.watch(filteredIncomesProvider(selectedDate));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                LucideIcons.wallet,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Control Financiero',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Resumen financiero personal',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.repeat),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RecurringManagerScreen(),
              ),
            ),
            tooltip: 'Suscripciones',
          ),
          IconButton(
            icon: const Icon(LucideIcons.trendingUp),
            onPressed: () {
              final expenses = recurringExpenses.value ?? [];
              final incomes = recurringIncomes.value ?? [];
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProjectionsScreen(
                    recurringExpenses: expenses,
                    recurringIncomes: incomes,
                  ),
                ),
              );
            },
            tooltip: 'Proyecciones',
          ),
          IconButton(
            icon: const Icon(LucideIcons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CategoryManager(),
              ),
            ),
            tooltip: 'Categorías',
          ),
        ],
      ),
      body: _buildBody(
        expensesAsync,
        incomesAsync,
        budgetsAsync,
        savingsAsync,
        filteredExpenses,
        filteredIncomes,
        selectedDate,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.layoutDashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.plusCircle),
            label: 'Registrar',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.list),
            label: 'Historial',
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    AsyncValue expensesAsync,
    AsyncValue incomesAsync,
    AsyncValue budgetsAsync,
    AsyncValue savingsAsync,
    List filteredExpenses,
    List filteredIncomes,
    DateTime? selectedDate,
  ) {
    // Verificar si hay algún error o carga
    if (expensesAsync.isLoading || incomesAsync.isLoading || 
        budgetsAsync.isLoading || savingsAsync.isLoading) {
      return const LoadingWidget(message: 'Cargando datos...');
    }

    if (expensesAsync.hasError) {
      return AppErrorWidget(
        message: 'Error al cargar gastos',
        onRetry: () => ref.invalidate(expensesProvider),
      );
    }

    final expenses = filteredExpenses;
    final incomes = filteredIncomes;
    final budgets = budgetsAsync.value ?? [];
    final savings = savingsAsync.value ?? [];

    switch (_currentIndex) {
      case 0:
        // Dashboard
        return _buildDashboard(expenses, incomes, budgets, savings, selectedDate);
      case 1:
        // Registrar
        return _buildRegisterSection();
      case 2:
        // Historial
        return _buildHistorySection(expenses, incomes, budgets, savings, selectedDate);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildDashboard(
    List expenses,
    List incomes,
    List budgets,
    List savings,
    DateTime? selectedDate,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(expensesProvider);
        ref.invalidate(incomesProvider);
        ref.invalidate(budgetsProvider);
        ref.invalidate(savingsProvider);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filtro de fecha
            const Center(child: DateFilter()),
            const SizedBox(height: 24),

            // Dashboard widget
            DashboardWidget(
              expenses: expenses.cast(),
              incomes: incomes.cast(),
              budgets: budgets.cast(),
              savings: savings.cast(),
              selectedDate: selectedDate,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nuevo Registro',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          const ExpenseForm(),
          const SizedBox(height: 12),
          const IncomeForm(),
          const SizedBox(height: 12),
          const BudgetForm(),
          const SizedBox(height: 12),
          const SavingGoalForm(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHistorySection(
    List expenses,
    List incomes,
    List budgets,
    List savings,
    DateTime? selectedDate,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(expensesProvider);
        ref.invalidate(incomesProvider);
        ref.invalidate(budgetsProvider);
        ref.invalidate(savingsProvider);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filtro de fecha
            const Center(child: DateFilter()),
            const SizedBox(height: 24),

            // Metas de ahorro
            const Text(
              'Metas de Ahorro',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SavingGoalList(savings: savings.cast()),
            const SizedBox(height: 24),

            // Ingresos
            const Text(
              'Ingresos Recientes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            IncomeList(incomes: incomes.cast()),
            const SizedBox(height: 24),

            // Presupuestos
            const Text(
              'Presupuestos Activos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            BudgetList(budgets: budgets.cast()),
            const SizedBox(height: 24),

            // Gastos
            const Text(
              'Gastos Recientes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ExpenseList(expenses: expenses.cast()),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
