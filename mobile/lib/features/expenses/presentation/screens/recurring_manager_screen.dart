import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:financial_control/shared/widgets/confirm_dialog.dart';
import 'package:financial_control/features/expenses/data/models/expense_model.dart';
import 'package:financial_control/features/expenses/presentation/providers/expense_provider.dart';
import 'package:financial_control/features/incomes/data/models/income_model.dart';
import 'package:financial_control/features/incomes/presentation/providers/income_provider.dart';

class RecurringManagerScreen extends ConsumerWidget {
  const RecurringManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recurringExpenses = ref.watch(recurringExpensesProvider);
    final recurringIncomes = ref.watch(recurringIncomesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Suscripciones'),
          leading: IconButton(
            icon: const Icon(LucideIcons.arrowLeft),
            onPressed: () => Navigator.pop(context),
          ),
          bottom: TabBar(
            tabs: const [
              Tab(text: 'Gastos'),
              Tab(text: 'Ingresos'),
            ],
            indicatorColor: Theme.of(context).primaryColor,
            labelColor: Theme.of(context).primaryColor,
          ),
        ),
        body: TabBarView(
          children: [
            // Tab de gastos recurrentes
            recurringExpenses.when(
              data: (expenses) => expenses.isEmpty
                  ? _buildEmptyState('No hay gastos recurrentes')
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: expenses.length,
                      itemBuilder: (context, index) {
                        final expense = expenses[index];
                        return _RecurringExpenseItem(
                          expense: expense,
                          isDark: isDark,
                          onCancel: () => _cancelExpenseRecurrence(context, ref, expense),
                        );
                      },
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
            
            // Tab de ingresos recurrentes
            recurringIncomes.when(
              data: (incomes) => incomes.isEmpty
                  ? _buildEmptyState('No hay ingresos recurrentes')
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: incomes.length,
                      itemBuilder: (context, index) {
                        final income = incomes[index];
                        return _RecurringIncomeItem(
                          income: income,
                          isDark: isDark,
                          onCancel: () => _cancelIncomeRecurrence(context, ref, income),
                        );
                      },
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            LucideIcons.repeat,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelExpenseRecurrence(
    BuildContext context,
    WidgetRef ref,
    Expense expense,
  ) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Cancelar Suscripción',
      message: '¿Estás seguro de cancelar esta suscripción? El gasto seguirá existiendo pero no se repetirá.',
      confirmText: 'Cancelar suscripción',
      type: DialogType.warning,
    );

    if (confirmed == true) {
      final success = await ref.read(recurringExpensesProvider.notifier).stopRecurrence(expense.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Suscripción cancelada' : 'Error al cancelar'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _cancelIncomeRecurrence(
    BuildContext context,
    WidgetRef ref,
    Income income,
  ) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Cancelar Recurrencia',
      message: '¿Estás seguro de cancelar esta recurrencia? El ingreso seguirá existiendo pero no se repetirá.',
      confirmText: 'Cancelar recurrencia',
      type: DialogType.warning,
    );

    if (confirmed == true) {
      final success = await ref.read(recurringIncomesProvider.notifier).stopRecurrence(income.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Recurrencia cancelada' : 'Error al cancelar'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}

class _RecurringExpenseItem extends StatelessWidget {
  final Expense expense;
  final bool isDark;
  final VoidCallback onCancel;

  const _RecurringExpenseItem({
    required this.expense,
    required this.isDark,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800.withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            LucideIcons.repeat,
            color: Colors.red,
            size: 20,
          ),
        ),
        title: Text(
          expense.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(expense.category),
            Text(
              expense.frequency?.label ?? '',
              style: TextStyle(
                color: Colors.purple.shade400,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '-S/ ${expense.amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            TextButton(
              onPressed: onCancel,
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecurringIncomeItem extends StatelessWidget {
  final Income income;
  final bool isDark;
  final VoidCallback onCancel;

  const _RecurringIncomeItem({
    required this.income,
    required this.isDark,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800.withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            LucideIcons.repeat,
            color: Colors.green,
            size: 20,
          ),
        ),
        title: Text(
          income.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(income.source),
            Text(
              income.frequency?.label ?? '',
              style: TextStyle(
                color: Colors.purple.shade400,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '+S/ ${income.amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            TextButton(
              onPressed: onCancel,
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
