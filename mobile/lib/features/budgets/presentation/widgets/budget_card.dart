import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions/extensions.dart';
import '../../../transactions/presentation/widgets/budget_recurring_warning.dart';
import '../../domain/entities/budget.dart';
import 'budget_progress_bar.dart';

/// Card de presupuesto — bloque financiero con estados suaves M3
class BudgetCard extends StatelessWidget {
  final Budget budget;
  final double spent;
  final double? recurringImpact;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const BudgetCard({
    super.key,
    required this.budget,
    required this.spent,
    this.recurringImpact,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final status = budget.status(spent);
    final percentage = budget.percentageUsed(spent);
    final remaining = budget.remainingAmount(spent);
    final percentInt = budget.percentageInt(spent);

    final containerBg = status.containerColor(colors);
    final onContainer = status.onContainerColor(colors);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header: icon + name + period chip + menu ──
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: containerBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      budget.isGeneral
                          ? Icons.account_balance_wallet_rounded
                          : Icons.category_rounded,
                      color: onContainer,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          budget.name,
                          style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (budget.categoryId != null && budget.categoryId!.isNotEmpty)
                          Text(
                            budget.categoryId!.capitalize,
                            style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                          ),
                      ],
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
                  // Actions
                  if (onEdit != null || onDelete != null)
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: colors.onSurfaceVariant,
                        size: 20,
                      ),
                      onSelected: (value) {
                        if (value == 'edit') onEdit?.call();
                        if (value == 'delete') onDelete?.call();
                      },
                      itemBuilder: (context) => [
                        if (onEdit != null)
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_rounded, size: 18),
                                SizedBox(width: 8),
                                Text('Editar'),
                              ],
                            ),
                          ),
                        if (onDelete != null)
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_rounded, size: 18, color: AppTheme.error),
                                const SizedBox(width: 8),
                                Text('Eliminar', style: TextStyle(color: AppTheme.error)),
                              ],
                            ),
                          ),
                      ],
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
                          spent.toCurrency(),
                          style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: onContainer,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'de ${budget.limit.toCurrency()}',
                          style: textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  // Large percentage
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: containerBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '$percentInt%',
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
              BudgetProgressBar(
                percentage: percentage,
                status: status,
              ),
              const SizedBox(height: 10),

              // ── Recurring warning (if impact > 70%) ──
              if (recurringImpact != null && recurringImpact! > 0.70) ...[
                BudgetRecurringWarning(impactPercentage: recurringImpact!),
                const SizedBox(height: 10),
              ],

              // ── Footer: status badge + remaining ──
              Row(
                children: [
                  if (status != BudgetStatus.normal) ...[
                    _StatusBadge(status: status, colors: colors),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      remaining >= 0
                          ? 'Quedan ${remaining.toCurrency()}'
                          : 'Excedido por ${remaining.abs().toCurrency()}',
                      style: textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                      textAlign: status == BudgetStatus.normal ? TextAlign.start : TextAlign.end,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Badge de estado con colores M3 container
class _StatusBadge extends StatelessWidget {
  final BudgetStatus status;
  final ColorScheme colors;

  const _StatusBadge({required this.status, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.containerColor(colors),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 14, color: status.onContainerColor(colors)),
          const SizedBox(width: 4),
          Text(
            status.displayName,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: status.onContainerColor(colors),
            ),
          ),
        ],
      ),
    );
  }
}
