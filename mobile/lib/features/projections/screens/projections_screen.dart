import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../shared/models/expense_model.dart';
import '../../../shared/models/income_model.dart';

class ProjectionsScreen extends StatefulWidget {
  const ProjectionsScreen({super.key});

  @override
  State<ProjectionsScreen> createState() => _ProjectionsScreenState();
}

class _ProjectionsScreenState extends State<ProjectionsScreen> {
  int _projectionMonths = 6;
  final Map<String, bool> _expandedMonths = {};

  @override
  void initState() {
    super.initState();
    // Expand first month by default
    final firstMonth = _getMonthYear(DateTime.now());
    _expandedMonths[firstMonth] = true;
  }

  String _getMonthYear(DateTime date) {
    // Capitalize first letter
    final formatted = DateFormat('MMMM yyyy').format(date);
    return formatted[0].toUpperCase() + formatted.substring(1);
  }

  void _toggleMonth(String monthYear) {
    setState(() {
      _expandedMonths[monthYear] = !(_expandedMonths[monthYear] ?? false);
    });
  }

  List<ProjectionMonth> _calculateProjections(
    List<Expense> recurringExpenses,
    List<Income> recurringIncomes,
  ) {
    final months = <ProjectionMonth>[];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final endDate = DateTime(today.year, today.month + _projectionMonths, 0);

    // Generate events for expenses
    final expenseEvents = <ProjectionEvent>[];
    for (var expense in recurringExpenses) {
      if (expense.nextOccurrence == null || expense.frequency == null) continue;

      var nextDate = DateTime.parse(expense.nextOccurrence!);
      nextDate = DateTime(nextDate.year, nextDate.month, nextDate.day);

      while (nextDate.compareTo(endDate) <= 0) {
        if (nextDate.compareTo(today) >= 0) {
          expenseEvents.add(ProjectionEvent(
            date: nextDate,
            type: 'expense',
            title: expense.title,
            amount: expense.amount,
            frequency: expense.frequency!,
          ));
        }

        // Advance date
        switch (expense.frequency) {
          case 'DAILY':
            nextDate = nextDate.add(const Duration(days: 1));
            break;
          case 'WEEKLY':
            nextDate = nextDate.add(const Duration(days: 7));
            break;
          case 'MONTHLY':
            nextDate = DateTime(nextDate.year, nextDate.month + 1, nextDate.day);
            break;
          case 'YEARLY':
            nextDate = DateTime(nextDate.year + 1, nextDate.month, nextDate.day);
            break;
        }
      }
    }

    // Generate events for incomes
    final incomeEvents = <ProjectionEvent>[];
    for (var income in recurringIncomes) {
      if (income.nextOccurrence == null || income.frequency == null) continue;

      var nextDate = DateTime.parse(income.nextOccurrence!);
      nextDate = DateTime(nextDate.year, nextDate.month, nextDate.day);

      while (nextDate.compareTo(endDate) <= 0) {
        if (nextDate.compareTo(today) >= 0) {
          incomeEvents.add(ProjectionEvent(
            date: nextDate,
            type: 'income',
            title: income.title,
            amount: income.amount,
            frequency: income.frequency!,
          ));
        }

        // Advance date
        switch (income.frequency) {
          case 'DAILY':
            nextDate = nextDate.add(const Duration(days: 1));
            break;
          case 'WEEKLY':
            nextDate = nextDate.add(const Duration(days: 7));
            break;
          case 'MONTHLY':
            nextDate = DateTime(nextDate.year, nextDate.month + 1, nextDate.day);
            break;
          case 'YEARLY':
            nextDate = DateTime(nextDate.year + 1, nextDate.month, nextDate.day);
            break;
        }
      }
    }

    // Group by month
    var currentMonth = DateTime(today.year, today.month, 1);
    for (int i = 0; i < _projectionMonths; i++) {
      final monthEnd = DateTime(currentMonth.year, currentMonth.month + 1, 0);
      final monthEvents = [
        ...expenseEvents.where((e) =>
            e.date.isAfter(currentMonth.subtract(const Duration(days: 1))) &&
            e.date.isBefore(monthEnd.add(const Duration(days: 1)))),
        ...incomeEvents.where((e) =>
            e.date.isAfter(currentMonth.subtract(const Duration(days: 1))) &&
            e.date.isBefore(monthEnd.add(const Duration(days: 1)))),
      ]..sort((a, b) => a.date.compareTo(b.date));

      final totalIncome = monthEvents
          .where((e) => e.type == 'income')
          .fold<double>(0, (sum, e) => sum + e.amount);
      final totalExpense = monthEvents
          .where((e) => e.type == 'expense')
          .fold<double>(0, (sum, e) => sum + e.amount);

      months.add(ProjectionMonth(
        monthYear: _getMonthYear(currentMonth),
        events: monthEvents,
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        balance: totalIncome - totalExpense,
      ));

      currentMonth = DateTime(currentMonth.year, currentMonth.month + 1, 1);
    }

    return months;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Proyecciones Financieras'),
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final recurringExpenses = provider.recurringExpenses;
          final recurringIncomes = provider.recurringIncomes;
          final projections = _calculateProjections(
            recurringExpenses,
            recurringIncomes,
          );

          return Column(
            children: [
              // Controls
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey.shade100,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [3, 6, 12].map((months) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text('$months Meses'),
                        selected: _projectionMonths == months,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _projectionMonths = months;
                              // Reset expanded months
                              _expandedMonths.clear();
                              if (projections.isNotEmpty) {
                                _expandedMonths[projections.first.monthYear] = true;
                              }
                            });
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Projections List
              Expanded(
                child: projections.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.calendar, size: 64, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text(
                              'No hay proyecciones disponibles',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Crea transacciones recurrentes para ver proyecciones',
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: projections.length,
                        itemBuilder: (context, index) {
                          final month = projections[index];
                          final isExpanded = _expandedMonths[month.monthYear] ?? false;

                          return Card(
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.grey.shade200),
                            ),
                            child: Column(
                              children: [
                                InkWell(
                                  onTap: () => _toggleMonth(month.monthYear),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isExpanded
                                              ? LucideIcons.chevronDown
                                              : LucideIcons.chevronRight,
                                          color: Colors.grey.shade600,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            month.monthYear,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  LucideIcons.trendingUp,
                                                  size: 16,
                                                  color: Colors.green,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '+\$${month.totalIncome.toStringAsFixed(0)}',
                                                  style: TextStyle(
                                                    color: Colors.green,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(width: 16),
                                            Row(
                                              children: [
                                                Icon(
                                                  LucideIcons.trendingDown,
                                                  size: 16,
                                                  color: Colors.red,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '-\$${month.totalExpense.toStringAsFixed(0)}',
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(width: 16),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: month.balance >= 0
                                                    ? Colors.green.shade50
                                                    : Colors.red.shade50,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                '\$${month.balance.toStringAsFixed(0)}',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: month.balance >= 0
                                                      ? Colors.green.shade700
                                                      : Colors.red.shade700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (isExpanded) ...[
                                  Divider(height: 1, color: Colors.grey.shade200),
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: month.events.isEmpty
                                        ? Text(
                                            'No hay movimientos proyectados',
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 12,
                                            ),
                                            textAlign: TextAlign.center,
                                          )
                                        : Column(
                                            children: month.events.map((event) {
                                              return Padding(
                                                padding: const EdgeInsets.only(bottom: 8),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      width: 8,
                                                      height: 8,
                                                      decoration: BoxDecoration(
                                                        color: event.type == 'income'
                                                            ? Colors.green
                                                            : Colors.red,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Expanded(
                                                      child: Text(
                                                        DateFormat('d MMM').format(event.date),
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.grey.shade600,
                                                        ),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      flex: 2,
                                                      child: Text(
                                                        event.title,
                                                        style: const TextStyle(
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.grey.shade100,
                                                        borderRadius: BorderRadius.circular(4),
                                                      ),
                                                      child: Text(
                                                        event.frequency,
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          color: Colors.grey.shade700,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Text(
                                                      '${event.type == 'income' ? '+' : '-'}\$${event.amount.toStringAsFixed(2)}',
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                        color: event.type == 'income'
                                                            ? Colors.green
                                                            : Colors.red,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ProjectionEvent {
  final DateTime date;
  final String type; // 'expense' or 'income'
  final String title;
  final double amount;
  final String frequency;

  ProjectionEvent({
    required this.date,
    required this.type,
    required this.title,
    required this.amount,
    required this.frequency,
  });
}

class ProjectionMonth {
  final String monthYear;
  final List<ProjectionEvent> events;
  final double totalIncome;
  final double totalExpense;
  final double balance;

  ProjectionMonth({
    required this.monthYear,
    required this.events,
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
  });
}

