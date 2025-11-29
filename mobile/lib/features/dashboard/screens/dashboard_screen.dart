import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../shared/models/expense_model.dart';
import '../../../shared/models/income_model.dart';
import '../../../shared/models/budget_model.dart';
import '../../../shared/models/saving_goal_model.dart';
import '../../../shared/widgets/modals/expenses_modal.dart';
import '../../../shared/widgets/modals/incomes_modal.dart';
import '../../../shared/widgets/modals/budgets_modal.dart';
import '../../../shared/widgets/modals/savings_modal.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Control Financiero',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.refreshCw, color: Colors.black87),
            onPressed: () => context.read<DashboardProvider>().loadData(),
          ),
          IconButton(
            icon: const Icon(LucideIcons.calendar, color: Colors.black87),
            onPressed: () => _showDatePicker(context),
          ),
          IconButton(
            icon: const Icon(LucideIcons.repeat, color: Colors.black87),
            onPressed: () => context.push('/recurring'),
            tooltip: 'Suscripciones',
          ),
          IconButton(
            icon: const Icon(LucideIcons.trendingUp, color: Colors.black87),
            onPressed: () => context.push('/projections'),
            tooltip: 'Proyecciones',
          ),
          IconButton(
            icon: const Icon(LucideIcons.settings, color: Colors.black87),
            onPressed: () => context.push('/categories'),
            tooltip: 'Categorías',
          ),
        ],
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.alertCircle, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${provider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadData(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final filteredExpenses = provider.filteredExpenses;
          final filteredIncomes = provider.filteredIncomes;
          final totalIncomes = filteredIncomes.fold<double>(0, (sum, i) => sum + i.amount);
          final totalExpenses = filteredExpenses.fold<double>(0, (sum, e) => sum + e.amount);
          final totalSavings = provider.savings.fold<double>(0, (sum, s) => sum + s.currentAmount);
          final balance = totalIncomes - totalExpenses;
          final availableBalance = balance - totalSavings;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Balance Card - Hero
                _buildHeroCard(balance, availableBalance),
                const SizedBox(height: 24),

                // Summary Cards
                _buildSummaryGrid(
                  totalIncomes,
                  totalExpenses,
                  totalSavings,
                  availableBalance,
                ),
                const SizedBox(height: 32),

                // Quick Actions
                _buildQuickActions(context),
                const SizedBox(height: 32),

                // Charts
                if (filteredExpenses.isNotEmpty || provider.budgets.isNotEmpty) ...[
                  _buildSectionTitle('Visualizaciones'),
                  const SizedBox(height: 16),
                  _buildChartsSection(context, provider, filteredExpenses),
                  const SizedBox(height: 32),
                ],

                // Recent Items
                _buildSectionTitle('Resumen'),
                const SizedBox(height: 16),

                // Savings
                if (provider.savings.isNotEmpty) ...[
                  _buildSectionCard(
                    context,
                    title: 'Metas de Ahorro',
                    icon: LucideIcons.piggyBank,
                    iconColor: Colors.purple,
                    count: provider.savings.length,
                    onTap: () => _showSavingsModal(context),
                    child: _buildSavingsPreview(provider.savings),
                  ),
                  const SizedBox(height: 16),
                ],

                // Incomes
                if (filteredIncomes.isNotEmpty) ...[
                  _buildSectionCard(
                    context,
                    title: 'Ingresos Recientes',
                    icon: LucideIcons.trendingUp,
                    iconColor: Colors.green,
                    count: filteredIncomes.length,
                    total: totalIncomes,
                    onTap: () => _showIncomesModal(context, filteredIncomes),
                    child: _buildIncomesPreview(filteredIncomes),
                  ),
                  const SizedBox(height: 16),
                ],

                // Budgets
                if (provider.budgets.isNotEmpty) ...[
                  _buildSectionCard(
                    context,
                    title: 'Presupuestos',
                    icon: LucideIcons.pieChart,
                    iconColor: Colors.blue,
                    count: provider.budgets.length,
                    onTap: () => _showBudgetsModal(context),
                    child: _buildBudgetsPreview(provider, filteredExpenses),
                  ),
                  const SizedBox(height: 16),
                ],

                // Expenses
                if (filteredExpenses.isNotEmpty) ...[
                  _buildSectionCard(
                    context,
                    title: 'Gastos Recientes',
                    icon: LucideIcons.trendingDown,
                    iconColor: Colors.red,
                    count: filteredExpenses.length,
                    total: totalExpenses,
                    onTap: () => _showExpensesModal(context, filteredExpenses),
                    child: _buildExpensesPreview(filteredExpenses),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroCard(double balance, double available) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo.shade600, Colors.indigo.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Balance Total',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${balance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.wallet, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Disponible: \$${available.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryGrid(
    double incomes,
    double expenses,
    double savings,
    double available,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildMiniCard(
            'Ingresos',
            incomes,
            Colors.green,
            LucideIcons.trendingUp,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMiniCard(
            'Gastos',
            expenses,
            Colors.red,
            LucideIcons.trendingDown,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMiniCard(
            'Ahorros',
            savings,
            Colors.blue,
            LucideIcons.piggyBank,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniCard(String label, double amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            '\$${(amount / 1000).toStringAsFixed(1)}k',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            context,
            'Agregar',
            LucideIcons.plus,
            Colors.indigo,
            () => context.push('/add'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            context,
            'Presupuesto',
            LucideIcons.pieChart,
            Colors.blue,
            () => _showAddBudgetDialog(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            context,
            'Meta',
            LucideIcons.target,
            Colors.purple,
            () => _showAddSavingDialog(context),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required int count,
    double? total,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$count ${count == 1 ? 'item' : 'items'}${total != null ? ' • \$${total.toStringAsFixed(2)}' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  LucideIcons.chevronRight,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildSavingsPreview(List<SavingGoal> savings) {
    return Column(
      children: savings.take(3).map((saving) {
        final progress = saving.targetAmount > 0
            ? (saving.currentAmount / saving.targetAmount).clamp(0.0, 1.0)
            : 0.0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      saving.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.grey.shade200,
                        color: Colors.purple,
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '\$${saving.currentAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildIncomesPreview(List<Income> incomes) {
    return Column(
      children: incomes.take(3).map((income) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  income.isRecurring ? LucideIcons.repeat : LucideIcons.dollarSign,
                  color: Colors.green,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      income.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      DateFormat('d MMM').format(income.date),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '+\$${income.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBudgetsPreview(
    DashboardProvider provider,
    List<Expense> expenses,
  ) {
    return Column(
      children: provider.budgets.take(3).map((budget) {
        final spent = expenses
            .where((e) => e.category == budget.category)
            .fold<double>(0, (sum, e) => sum + e.amount);
        final progress = budget.amount > 0
            ? (spent / budget.amount).clamp(0.0, 1.0)
            : 0.0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      budget.category,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.grey.shade200,
                        color: progress > 0.9 ? Colors.red : Colors.blue,
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: progress > 0.9 ? Colors.red : Colors.blue,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildExpensesPreview(List<Expense> expenses) {
    return Column(
      children: expenses.take(3).map((expense) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  expense.isRecurring ? LucideIcons.repeat : LucideIcons.shoppingBag,
                  color: Colors.red,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${DateFormat('d MMM').format(expense.date)} • ${expense.category}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '-\$${expense.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChartsSection(
    BuildContext context,
    DashboardProvider provider,
    List<Expense> filteredExpenses,
  ) {
    return Column(
      children: [
        if (filteredExpenses.isNotEmpty) ...[
          _buildExpensesByCategoryChart(filteredExpenses),
          const SizedBox(height: 16),
        ],
        if (provider.budgets.isNotEmpty) ...[
          _buildBudgetVsSpentChart(provider, filteredExpenses),
          const SizedBox(height: 16),
        ],
        _buildBalanceFlowChart(
          provider.filteredIncomes.fold<double>(0, (sum, i) => sum + i.amount),
          filteredExpenses.fold<double>(0, (sum, e) => sum + e.amount),
          provider.savings.fold<double>(0, (sum, s) => sum + s.currentAmount),
        ),
      ],
    );
  }

  Widget _buildExpensesByCategoryChart(List<Expense> expenses) {
    final grouped = <String, double>{};
    for (var expense in expenses) {
      grouped[expense.category] = (grouped[expense.category] ?? 0) + expense.amount;
    }

    if (grouped.isEmpty) return const SizedBox.shrink();

    final colors = [
      Colors.red,
      Colors.orange,
      Colors.amber,
      Colors.blue,
      Colors.indigo,
      Colors.purple,
      Colors.pink,
      Colors.teal,
    ];

    final pieData = grouped.entries.toList();
    final total = grouped.values.fold<double>(0, (sum, val) => sum + val);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gastos por Categoría',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: PieChart(
                    PieChartData(
                      sections: pieData.asMap().entries.map((entry) {
                        final index = entry.key;
                        final data = entry.value;
                        final percentage = (data.value / total * 100);
                        return PieChartSectionData(
                          value: data.value,
                          title: '${percentage.toStringAsFixed(1)}%',
                          color: colors[index % colors.length],
                          radius: 60,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        );
                      }).toList(),
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: pieData.asMap().entries.map((entry) {
                      final index = entry.key;
                      final data = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: colors[index % colors.length],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                data.key,
                                style: const TextStyle(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetVsSpentChart(
    DashboardProvider provider,
    List<Expense> filteredExpenses,
  ) {
    final budgets = provider.budgets;
    if (budgets.isEmpty) return const SizedBox.shrink();

    final budgetData = budgets.map((b) => b.amount).toList();
    final spentData = budgets.map((b) {
      return filteredExpenses
          .where((e) => e.category == b.category)
          .fold<double>(0, (sum, e) => sum + e.amount);
    }).toList();
    final categories = budgets.map((b) => b.category).toList();

    final maxValue = [
      ...budgetData,
      ...spentData,
    ].reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Presupuesto vs Gasto',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxValue * 1.2,
                barTouchData: BarTouchData(enabled: true),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < categories.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              categories[index].length > 8
                                  ? '${categories[index].substring(0, 8)}...'
                                  : categories[index],
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        }
                        return const Text('');
                      },
                      reservedSize: 40,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '\$${(value / 1000).toStringAsFixed(1)}k',
                          style: const TextStyle(fontSize: 10),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(show: true),
                borderData: FlBorderData(show: true),
                barGroups: [
                  ...budgetData.asMap().entries.map((entry) {
                    final index = entry.key;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: budgetData[index],
                          color: Colors.green,
                          width: 12,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                        BarChartRodData(
                          toY: spentData[index],
                          color: Colors.blue,
                          width: 12,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                      barsSpace: 4,
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(Colors.green, 'Presupuesto'),
              const SizedBox(width: 16),
              _buildLegendItem(Colors.blue, 'Gastado'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceFlowChart(
    double totalIncomes,
    double totalExpenses,
    double totalSavings,
  ) {
    final total = totalIncomes + totalExpenses + totalSavings;
    if (total == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Flujo de Dinero',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: totalIncomes,
                    title: 'Ingresos',
                    color: Colors.green,
                    radius: 60,
                  ),
                  PieChartSectionData(
                    value: totalExpenses,
                    title: 'Gastos',
                    color: Colors.red,
                    radius: 60,
                  ),
                  PieChartSectionData(
                    value: totalSavings,
                    title: 'Ahorros',
                    color: Colors.blue,
                    radius: 60,
                  ),
                ],
                sectionsSpace: 2,
                centerSpaceRadius: 50,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  void _showDatePicker(BuildContext context) async {
    final provider = context.read<DashboardProvider>();
    final picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      provider.setSelectedDate(picked);
    }
  }

  void _showExpensesModal(BuildContext context, List<Expense> expenses) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ExpensesModal(expenses: expenses),
    );
  }

  void _showIncomesModal(BuildContext context, List<Income> incomes) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => IncomesModal(incomes: incomes),
    );
  }

  void _showBudgetsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const BudgetsModal(),
    );
  }

  void _showSavingsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SavingsModal(),
    );
  }

  void _showAddBudgetDialog(BuildContext context) {
    // Placeholder - implementar diálogo de crear presupuesto
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Funcionalidad de crear presupuesto'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAddSavingDialog(BuildContext context) {
    // Placeholder - implementar diálogo de crear meta
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Funcionalidad de crear meta de ahorro'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
