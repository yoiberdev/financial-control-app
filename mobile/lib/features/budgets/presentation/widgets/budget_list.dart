import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:financial_control/core/utils/formatters.dart';
import 'package:financial_control/shared/widgets/confirm_dialog.dart';
import 'package:financial_control/shared/widgets/loading_widget.dart';
import 'package:financial_control/features/budgets/data/models/budget_model.dart';
import 'package:financial_control/features/budgets/presentation/providers/budget_provider.dart';
import 'package:financial_control/features/expenses/presentation/providers/expense_provider.dart';

class BudgetList extends ConsumerWidget {
  final List<Budget> budgets;

  const BudgetList({super.key, required this.budgets});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (budgets.isEmpty) {
      return const EmptyWidget(
        message: 'No hay presupuestos activos',
        icon: LucideIcons.target,
      );
    }

    final expenses = ref.watch(expensesProvider).value ?? [];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: budgets.length,
      itemBuilder: (context, index) {
        final budget = budgets[index];
        // Calcular gasto actual por categoría
        final categoryExpenses = expenses
            .where((e) => e.category == budget.category)
            .fold(0.0, (sum, e) => sum + e.amount);
        
        return _BudgetItem(
          budget: budget,
          spent: categoryExpenses,
          onDelete: () => _confirmDelete(context, ref, budget),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Budget budget,
  ) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Eliminar Presupuesto',
      message: '¿Estás seguro de que deseas eliminar este presupuesto?',
      confirmText: 'Eliminar',
      type: DialogType.danger,
    );

    if (confirmed == true) {
      final success = await ref.read(budgetsProvider.notifier).removeBudget(budget.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Presupuesto eliminado' : 'Error al eliminar'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}

class _BudgetItem extends StatelessWidget {
  final Budget budget;
  final double spent;
  final VoidCallback onDelete;

  const _BudgetItem({
    required this.budget,
    required this.spent,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final percentage = budget.amount > 0 ? (spent / budget.amount) : 0.0;
    final isOverBudget = percentage > 1;

    Color progressColor;
    if (percentage < 0.7) {
      progressColor = Colors.green;
    } else if (percentage < 0.9) {
      progressColor = Colors.amber;
    } else {
      progressColor = Colors.red;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800.withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    LucideIcons.target,
                    color: Colors.amber,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        budget.category,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        budget.period.label,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    LucideIcons.trash2,
                    size: 18,
                    color: Colors.grey.shade500,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Barra de progreso
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percentage.clamp(0.0, 1.0),
                backgroundColor: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
                color: progressColor,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 12),
            
            // Montos
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                    ),
                    children: [
                      TextSpan(
                        text: Formatters.formatCurrency(spent),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: progressColor,
                        ),
                      ),
                      const TextSpan(text: ' de '),
                      TextSpan(
                        text: Formatters.formatCurrency(budget.amount),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: progressColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${(percentage * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: progressColor,
                    ),
                  ),
                ),
              ],
            ),
            
            if (isOverBudget) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.alertTriangle,
                      size: 14,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Presupuesto excedido en ${Formatters.formatCurrency(spent - budget.amount)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
