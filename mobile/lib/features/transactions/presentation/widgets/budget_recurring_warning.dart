import 'package:flutter/material.dart';

/// Widget de warning para mostrar en BudgetCard cuando los gastos
/// recurrentes consumirán más del 70% del presupuesto
class BudgetRecurringWarning extends StatelessWidget {
  final double impactPercentage;

  const BudgetRecurringWarning({
    super.key,
    required this.impactPercentage,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final percentText = (impactPercentage * 100).toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: colors.onTertiaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Los gastos recurrentes consumirán ~$percentText% de este presupuesto',
              style: textTheme.bodySmall?.copyWith(
                color: colors.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
