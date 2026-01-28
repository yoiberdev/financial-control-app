import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:financial_control/core/theme/app_theme.dart';
import 'package:financial_control/core/utils/formatters.dart';
import 'package:financial_control/shared/widgets/summary_card.dart';
import 'package:financial_control/features/expenses/data/models/expense_model.dart';
import 'package:financial_control/features/incomes/data/models/income_model.dart';
import 'package:financial_control/features/budgets/data/models/budget_model.dart';
import 'package:financial_control/features/savings/data/models/saving_model.dart';

class DashboardWidget extends StatelessWidget {
  final List<Expense> expenses;
  final List<Income> incomes;
  final List<Budget> budgets;
  final List<SavingGoal> savings;
  final DateTime? selectedDate;

  const DashboardWidget({
    super.key,
    required this.expenses,
    required this.incomes,
    required this.budgets,
    required this.savings,
    this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    final totalIncome = incomes.fold(0.0, (sum, i) => sum + i.amount);
    final totalExpenses = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final totalSavings = savings.fold(0.0, (sum, s) => sum + s.currentAmount);
    final balance = totalIncome - totalExpenses - totalSavings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tarjetas de resumen
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            SummaryCard(
              title: 'Total Ingresos',
              value: Formatters.formatCurrency(totalIncome),
              icon: LucideIcons.trendingUp,
              color: Colors.green,
            ),
            SummaryCard(
              title: 'Total Gastos',
              value: Formatters.formatCurrency(totalExpenses),
              icon: LucideIcons.trendingDown,
              color: Colors.red,
            ),
            SummaryCard(
              title: 'Total Ahorros',
              value: Formatters.formatCurrency(totalSavings),
              icon: LucideIcons.piggyBank,
              color: Colors.indigo,
            ),
            SummaryCard(
              title: 'Balance Disponible',
              value: Formatters.formatCurrency(balance),
              icon: LucideIcons.wallet,
              color: balance >= 0 ? Colors.blue : Colors.red,
              isPositive: balance >= 0,
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Gráfico de flujo de dinero
        if (totalIncome > 0 || totalExpenses > 0 || totalSavings > 0) ...[
          _buildMoneyFlowChart(context, totalIncome, totalExpenses, totalSavings),
          const SizedBox(height: 24),
        ],

        // Gráfico de gastos por categoría
        if (expenses.isNotEmpty) ...[
          _buildExpensesByCategoryChart(context),
          const SizedBox(height: 24),
        ],

        // Gráfico de presupuesto vs gastos
        if (budgets.isNotEmpty) ...[
          _buildBudgetVsExpensesChart(context),
        ],
      ],
    );
  }

  Widget _buildMoneyFlowChart(
    BuildContext context,
    double income,
    double expenses,
    double savings,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = income + expenses + savings;
    if (total == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800.withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Flujo de Dinero',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 50,
                sections: [
                  PieChartSectionData(
                    value: income,
                    color: Colors.green,
                    title: '${((income / total) * 100).toStringAsFixed(0)}%',
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    radius: 60,
                  ),
                  PieChartSectionData(
                    value: expenses,
                    color: Colors.red,
                    title: '${((expenses / total) * 100).toStringAsFixed(0)}%',
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    radius: 60,
                  ),
                  PieChartSectionData(
                    value: savings,
                    color: Colors.indigo,
                    title: '${((savings / total) * 100).toStringAsFixed(0)}%',
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    radius: 60,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _legendItem('Ingresos', Colors.green),
              _legendItem('Gastos', Colors.red),
              _legendItem('Ahorros', Colors.indigo),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesByCategoryChart(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Agrupar gastos por categoría
    final Map<String, double> categoryTotals = {};
    for (final expense in expenses) {
      categoryTotals[expense.category] = 
          (categoryTotals[expense.category] ?? 0) + expense.amount;
    }

    if (categoryTotals.isEmpty) return const SizedBox.shrink();

    final total = categoryTotals.values.fold(0.0, (a, b) => a + b);
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800.withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gastos por Categoría',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: sortedCategories.asMap().entries.map((entry) {
                  final index = entry.key;
                  final data = entry.value;
                  final color = AppTheme.categoryColors[index % AppTheme.categoryColors.length];
                  return PieChartSectionData(
                    value: data.value,
                    color: color,
                    title: '${((data.value / total) * 100).toStringAsFixed(0)}%',
                    titleStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    radius: 50,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: sortedCategories.asMap().entries.map((entry) {
              final index = entry.key;
              final data = entry.value;
              final color = AppTheme.categoryColors[index % AppTheme.categoryColors.length];
              return _legendItem(data.key, color);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetVsExpensesChart(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Calcular gastos por categoría
    final Map<String, double> categoryExpenses = {};
    for (final expense in expenses) {
      categoryExpenses[expense.category] = 
          (categoryExpenses[expense.category] ?? 0) + expense.amount;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800.withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Presupuesto vs Gastos',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: budgets.map((b) => b.amount).reduce((a, b) => a > b ? a : b) * 1.2,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= budgets.length) {
                          return const Text('');
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            budgets[value.toInt()].category.length > 8
                                ? '${budgets[value.toInt()].category.substring(0, 8)}...'
                                : budgets[value.toInt()].category,
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                            ),
                          ),
                        );
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          Formatters.formatCurrency(value).replaceAll('S/ ', ''),
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: budgets.isNotEmpty 
                      ? budgets.map((b) => b.amount).reduce((a, b) => a > b ? a : b) / 4
                      : 100,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: budgets.asMap().entries.map((entry) {
                  final index = entry.key;
                  final budget = entry.value;
                  final spent = categoryExpenses[budget.category] ?? 0;
                  
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: budget.amount,
                        color: Colors.blue.withOpacity(0.3),
                        width: 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                      BarChartRodData(
                        toY: spent,
                        color: spent > budget.amount ? Colors.red : Colors.green,
                        width: 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legendItem('Presupuesto', Colors.blue.withOpacity(0.3)),
              const SizedBox(width: 24),
              _legendItem('Gastado', Colors.green),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}
