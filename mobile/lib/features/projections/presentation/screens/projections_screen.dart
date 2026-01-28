import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:financial_control/core/constants/enums.dart';
import 'package:financial_control/core/utils/formatters.dart';
import 'package:financial_control/features/expenses/data/models/expense_model.dart';
import 'package:financial_control/features/incomes/data/models/income_model.dart';

class ProjectionsScreen extends ConsumerStatefulWidget {
  final List<Expense> recurringExpenses;
  final List<Income> recurringIncomes;

  const ProjectionsScreen({
    super.key,
    required this.recurringExpenses,
    required this.recurringIncomes,
  });

  @override
  ConsumerState<ProjectionsScreen> createState() => _ProjectionsScreenState();
}

class _ProjectionsScreenState extends ConsumerState<ProjectionsScreen> {
  int _selectedMonths = 3;
  final Set<String> _expandedMonths = {};

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final projections = _calculateProjections();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Proyecciones'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Selector de período
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [3, 6, 12].map((months) {
                final isSelected = _selectedMonths == months;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedMonths = months),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$months meses',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected ? Colors.white : null,
                          fontWeight: isSelected ? FontWeight.w600 : null,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Lista de proyecciones
          Expanded(
            child: projections.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          LucideIcons.calendar,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay transacciones recurrentes',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: projections.length,
                    itemBuilder: (context, index) {
                      final month = projections.keys.elementAt(index);
                      final data = projections[month]!;
                      final isExpanded = _expandedMonths.contains(month);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.grey.shade800.withOpacity(0.5)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? Colors.grey.shade700
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: Column(
                          children: [
                            // Header del mes
                            InkWell(
                              onTap: () {
                                setState(() {
                                  if (isExpanded) {
                                    _expandedMonths.remove(month);
                                  } else {
                                    _expandedMonths.add(month);
                                  }
                                });
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            month,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${data['transactions'].length} transacciones',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Balance: ${Formatters.formatCurrency(data['balance'])}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: data['balance'] >= 0
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '+${Formatters.formatCurrency(data['income'])} / -${Formatters.formatCurrency(data['expense'])}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      isExpanded
                                          ? LucideIcons.chevronUp
                                          : LucideIcons.chevronDown,
                                      color: Colors.grey,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Detalle de transacciones
                            if (isExpanded)
                              Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      color: isDark
                                          ? Colors.grey.shade700
                                          : Colors.grey.shade200,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  children: (data['transactions'] as List)
                                      .map<Widget>((tx) {
                                    final isIncome = tx['type'] == 'income';
                                    return ListTile(
                                      dense: true,
                                      leading: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: isIncome
                                              ? Colors.green.withOpacity(0.1)
                                              : Colors.red.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          isIncome
                                              ? LucideIcons.trendingUp
                                              : LucideIcons.trendingDown,
                                          size: 18,
                                          color: isIncome
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                      ),
                                      title: Text(
                                        tx['title'],
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      subtitle: Text(
                                        Formatters.formatDate(tx['date']),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                      trailing: Text(
                                        '${isIncome ? '+' : '-'}${Formatters.formatCurrency(tx['amount'])}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: isIncome
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Map<String, Map<String, dynamic>> _calculateProjections() {
    final Map<String, Map<String, dynamic>> projections = {};
    final now = DateTime.now();

    for (int i = 0; i < _selectedMonths; i++) {
      final targetMonth = DateTime(now.year, now.month + i + 1);
      final monthKey = Formatters.formatMonthYear(targetMonth);

      projections[monthKey] = {
        'income': 0.0,
        'expense': 0.0,
        'balance': 0.0,
        'transactions': <Map<String, dynamic>>[],
      };

      // Proyectar ingresos recurrentes
      for (final income in widget.recurringIncomes) {
        if (income.frequency != null) {
          final dates = _getOccurrencesInMonth(
            income.date,
            income.frequency!,
            targetMonth,
          );
          for (final date in dates) {
            projections[monthKey]!['income'] += income.amount;
            (projections[monthKey]!['transactions'] as List).add({
              'type': 'income',
              'title': income.title,
              'amount': income.amount,
              'date': date,
            });
          }
        }
      }

      // Proyectar gastos recurrentes
      for (final expense in widget.recurringExpenses) {
        if (expense.frequency != null) {
          final dates = _getOccurrencesInMonth(
            expense.date,
            expense.frequency!,
            targetMonth,
          );
          for (final date in dates) {
            projections[monthKey]!['expense'] += expense.amount;
            (projections[monthKey]!['transactions'] as List).add({
              'type': 'expense',
              'title': expense.title,
              'amount': expense.amount,
              'date': date,
            });
          }
        }
      }

      // Calcular balance
      projections[monthKey]!['balance'] =
          projections[monthKey]!['income'] - projections[monthKey]!['expense'];

      // Ordenar transacciones por fecha
      (projections[monthKey]!['transactions'] as List)
          .sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
    }

    return projections;
  }

  List<DateTime> _getOccurrencesInMonth(
    DateTime startDate,
    Frequency frequency,
    DateTime targetMonth,
  ) {
    final List<DateTime> occurrences = [];
    final firstDayOfMonth = DateTime(targetMonth.year, targetMonth.month, 1);
    final lastDayOfMonth = DateTime(targetMonth.year, targetMonth.month + 1, 0);

    DateTime current = startDate;
    
    // Avanzar hasta el mes objetivo
    while (current.isBefore(firstDayOfMonth)) {
      current = _getNextOccurrence(current, frequency);
    }

    // Recopilar todas las ocurrencias en el mes
    while (!current.isAfter(lastDayOfMonth)) {
      occurrences.add(current);
      current = _getNextOccurrence(current, frequency);
    }

    return occurrences;
  }

  DateTime _getNextOccurrence(DateTime date, Frequency frequency) {
    switch (frequency) {
      case Frequency.daily:
        return date.add(const Duration(days: 1));
      case Frequency.weekly:
        return date.add(const Duration(days: 7));
      case Frequency.monthly:
        return DateTime(date.year, date.month + 1, date.day);
      case Frequency.yearly:
        return DateTime(date.year + 1, date.month, date.day);
    }
  }
}
