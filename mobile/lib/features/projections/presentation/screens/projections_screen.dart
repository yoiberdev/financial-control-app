import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/utils/formatters.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';

/// Pantalla de proyecciones financieras basada en transacciones recurrentes
class ProjectionsScreen extends ConsumerStatefulWidget {
  const ProjectionsScreen({super.key});

  @override
  ConsumerState<ProjectionsScreen> createState() => _ProjectionsScreenState();
}

class _ProjectionsScreenState extends ConsumerState<ProjectionsScreen> {
  int _selectedMonths = 3;
  final Set<String> _expandedMonths = {};

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final recurringAsync = ref.watch(recurringTransactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Proyecciones'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: recurringAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.alertCircle, size: 48, color: colors.error),
              const SizedBox(height: 16),
              Text(
                'Error al cargar proyecciones',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(recurringTransactionsProvider),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        data: (recurringTransactions) =>
            _buildContent(context, recurringTransactions),
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<Transaction> recurringTransactions) {
    final colors = Theme.of(context).colorScheme;
    final projections = _calculateProjections(recurringTransactions);

    return Column(
      children: [
        // Selector de período
        _buildPeriodSelector(context),

        // Lista de proyecciones
        Expanded(
          child: projections.isEmpty
              ? _buildEmptyState(colors)
              : _buildProjectionsList(context, projections),
        ),
      ],
    );
  }

  Widget _buildPeriodSelector(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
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
                  borderRadius: BorderRadius.circular(14),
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
    );
  }

  Widget _buildEmptyState(ColorScheme colors) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            LucideIcons.calendar,
            size: 64,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay transacciones recurrentes',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Las proyecciones se basan en tus\ngastos e ingresos recurrentes',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectionsList(
    BuildContext context,
    Map<String, _MonthProjection> projections,
  ) {
    final colors = Theme.of(context).colorScheme;
    
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: projections.length,
      itemBuilder: (context, index) {
        final month = projections.keys.elementAt(index);
        final data = projections[month]!;
        final isExpanded = _expandedMonths.contains(month);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            children: [
              // Header del mes
              _buildMonthHeader(context, month, data, isExpanded),

              // Detalle de transacciones
              if (isExpanded)
                _buildTransactionDetails(context, data.transactions),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMonthHeader(
    BuildContext context,
    String month,
    _MonthProjection data,
    bool isExpanded,
  ) {
    final colors = Theme.of(context).colorScheme;
    
    return InkWell(
      onTap: () {
        setState(() {
          if (isExpanded) {
            _expandedMonths.remove(month);
          } else {
            _expandedMonths.add(month);
          }
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                    '${data.transactions.length} transacciones',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Balance: ${Formatters.formatCurrency(data.balance)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: data.balance >= 0 ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '+${Formatters.formatCurrency(data.totalIncome)} / -${Formatters.formatCurrency(data.totalExpense)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Icon(
              isExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionDetails(
    BuildContext context,
    List<_ProjectedTransaction> transactions,
  ) {
    final colors = Theme.of(context).colorScheme;
    
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.outlineVariant),
        ),
      ),
      child: Column(
        children: transactions.map((tx) {
          final isIncome = tx.type == TransactionType.income;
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
                isIncome ? LucideIcons.trendingUp : LucideIcons.trendingDown,
                size: 18,
                color: isIncome ? Colors.green : Colors.red,
              ),
            ),
            title: Text(
              tx.description,
              style: const TextStyle(fontSize: 14),
            ),
            subtitle: Text(
              Formatters.formatDate(tx.date),
              style: TextStyle(
                fontSize: 12,
                color: colors.onSurfaceVariant,
              ),
            ),
            trailing: Text(
              '${isIncome ? '+' : '-'}${Formatters.formatCurrency(tx.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isIncome ? Colors.green : Colors.red,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Map<String, _MonthProjection> _calculateProjections(
    List<Transaction> recurringTransactions,
  ) {
    final Map<String, _MonthProjection> projections = {};
    final now = DateTime.now();

    for (int i = 0; i < _selectedMonths; i++) {
      final targetMonth = DateTime(now.year, now.month + i + 1);
      final monthKey = Formatters.formatMonthYear(targetMonth);

      final monthProjection = _MonthProjection();

      for (final transaction in recurringTransactions) {
        if (transaction.recurrenceFrequency != null) {
          final dates = _getOccurrencesInMonth(
            transaction.date,
            transaction.recurrenceFrequency!,
            targetMonth,
            transaction.recurrenceEndDate,
          );
          
          for (final date in dates) {
            final projected = _ProjectedTransaction(
              type: transaction.type,
              description: transaction.description,
              amount: transaction.amount,
              date: date,
              originalTransactionId: transaction.id,
            );
            
            monthProjection.transactions.add(projected);
            
            if (transaction.type == TransactionType.income) {
              monthProjection.totalIncome += transaction.amount;
            } else {
              monthProjection.totalExpense += transaction.amount;
            }
          }
        }
      }

      // Solo agregar si tiene transacciones
      if (monthProjection.transactions.isNotEmpty) {
        // Ordenar transacciones por fecha
        monthProjection.transactions.sort((a, b) => a.date.compareTo(b.date));
        projections[monthKey] = monthProjection;
      }
    }

    return projections;
  }

  List<DateTime> _getOccurrencesInMonth(
    DateTime startDate,
    RecurrenceFrequency frequency,
    DateTime targetMonth,
    DateTime? endDate,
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
      // Verificar si no excede la fecha de fin
      if (endDate != null && current.isAfter(endDate)) {
        break;
      }
      occurrences.add(current);
      current = _getNextOccurrence(current, frequency);
    }

    return occurrences;
  }

  DateTime _getNextOccurrence(DateTime date, RecurrenceFrequency frequency) {
    switch (frequency) {
      case RecurrenceFrequency.daily:
        return date.add(const Duration(days: 1));
      case RecurrenceFrequency.weekly:
        return date.add(const Duration(days: 7));
      case RecurrenceFrequency.biweekly:
        return date.add(const Duration(days: 14));
      case RecurrenceFrequency.monthly:
        return DateTime(date.year, date.month + 1, date.day);
      case RecurrenceFrequency.yearly:
        return DateTime(date.year + 1, date.month, date.day);
    }
  }
}

/// Proyección de un mes
class _MonthProjection {
  double totalIncome = 0.0;
  double totalExpense = 0.0;
  final List<_ProjectedTransaction> transactions = [];

  double get balance => totalIncome - totalExpense;
}

/// Transacción proyectada
class _ProjectedTransaction {
  final TransactionType type;
  final String description;
  final double amount;
  final DateTime date;
  final String originalTransactionId;

  const _ProjectedTransaction({
    required this.type,
    required this.description,
    required this.amount,
    required this.date,
    required this.originalTransactionId,
  });
}
