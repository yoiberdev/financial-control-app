import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:financial_control/core/utils/formatters.dart';
import 'package:financial_control/shared/widgets/confirm_dialog.dart';
import 'package:financial_control/features/budgets/data/models/budget_model.dart';
import 'package:financial_control/features/budgets/presentation/providers/budget_provider.dart';
import 'package:financial_control/features/expenses/presentation/providers/expense_provider.dart';

class BudgetList extends ConsumerWidget {
  final List<Budget> budgets;

  const BudgetList({super.key, required this.budgets});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (budgets.isEmpty) {
      return _BudgetEmptyState();
    }

    final expenses = ref.watch(expensesProvider).value ?? [];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: budgets.length,
      itemBuilder: (context, index) {
        final budget = budgets[index];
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

// ═══════════════════════════════════════════════════════════════════
// Premium Empty State
// ═══════════════════════════════════════════════════════════════════

class _BudgetEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 80,
              color: colors.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Sin presupuestos',
              style: textTheme.titleLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Crea tu primer presupuesto para\ncontrolar tus gastos por categoría',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: null,
              icon: const Icon(LucideIcons.plus),
              label: const Text('Crear presupuesto'),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Budget Item — bloque financiero con M3 container colors
// ═══════════════════════════════════════════════════════════════════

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
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final percentage = budget.amount > 0 ? (spent / budget.amount) : 0.0;
    final isOverBudget = percentage > 1;
    final remaining = budget.amount - spent;

    // M3 container colors based on status
    Color containerBg;
    Color onContainer;
    if (percentage < 0.7) {
      containerBg = colors.primaryContainer;
      onContainer = colors.onPrimaryContainer;
    } else if (percentage < 0.9) {
      containerBg = colors.tertiaryContainer;
      onContainer = colors.onTertiaryContainer;
    } else {
      containerBg = colors.errorContainer;
      onContainer = colors.onErrorContainer;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header: icon + name + period chip + delete ──
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: containerBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    LucideIcons.target,
                    color: onContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    budget.category,
                    style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                // Period chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    budget.period.label,
                    style: textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    LucideIcons.trash2,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Large amounts ──
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Formatters.formatCurrency(spent),
                        style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: onContainer,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'de ${Formatters.formatCurrency(budget.amount)}',
                        style: textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: containerBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${(percentage * 100).toStringAsFixed(0)}%',
                    style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: onContainer,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── Progress bar (thick) ──
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LinearProgressIndicator(
                value: percentage.clamp(0.0, 1.0),
                backgroundColor: colors.surfaceContainerHighest,
                color: onContainer,
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 10),

            // ── Footer: status + remaining ──
            Row(
              children: [
                if (isOverBudget) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.alertTriangle,
                          size: 14,
                          color: colors.onErrorContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Excedido por ${Formatters.formatCurrency(spent - budget.amount)}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: colors.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else
                  Text(
                    'Quedan ${Formatters.formatCurrency(remaining)}',
                    style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
