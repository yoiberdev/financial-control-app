import 'package:flutter/material.dart';

import '../../domain/entities/budget.dart';

/// Barra de progreso animada para presupuestos
/// Usa colores M3 container según el estado
class BudgetProgressBar extends StatelessWidget {
  final double percentage;
  final BudgetStatus? status;
  final double height;

  const BudgetProgressBar({
    super.key,
    required this.percentage,
    this.status,
    this.height = 12,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final effectiveStatus = status ?? _statusFromPercentage(percentage);
    final barColor = effectiveStatus.onContainerColor(colors);
    final clamped = percentage.clamp(0.0, 1.0);

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                width: constraints.maxWidth * clamped,
                height: height,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  BudgetStatus _statusFromPercentage(double pct) {
    if (pct >= 1.0) return BudgetStatus.exceeded;
    if (pct >= 0.7) return BudgetStatus.warning;
    return BudgetStatus.normal;
  }
}
