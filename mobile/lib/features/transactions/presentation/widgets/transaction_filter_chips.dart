import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions/extensions.dart';
import '../../domain/entities/transaction.dart';

/// Widget de filtros para transacciones
class TransactionFilterChips extends StatelessWidget {
  final TransactionFilter filter;
  final ValueChanged<TransactionFilter> onFilterChanged;

  const TransactionFilterChips({
    super.key,
    required this.filter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          // Filtros de período
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _PeriodChip(
                  label: 'Hoy',
                  isSelected: _isPeriodSelected(DateRangeType.today),
                  onTap: () => _selectPeriod(DateRangeType.today),
                ),
                const SizedBox(width: 8),
                _PeriodChip(
                  label: 'Semana',
                  isSelected: _isPeriodSelected(DateRangeType.week),
                  onTap: () => _selectPeriod(DateRangeType.week),
                ),
                const SizedBox(width: 8),
                _PeriodChip(
                  label: 'Mes',
                  isSelected: _isPeriodSelected(DateRangeType.month),
                  onTap: () => _selectPeriod(DateRangeType.month),
                ),
                const SizedBox(width: 8),
                _PeriodChip(
                  label: 'Año',
                  isSelected: _isPeriodSelected(DateRangeType.year),
                  onTap: () => _selectPeriod(DateRangeType.year),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Filtros de tipo
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _TypeChip(
                  label: 'Todos',
                  isSelected: filter.type == null,
                  onTap: () => onFilterChanged(filter.copyWith(type: null)),
                ),
                const SizedBox(width: 8),
                _TypeChip(
                  label: 'Gastos',
                  icon: Icons.arrow_downward_rounded,
                  color: AppTheme.error,
                  isSelected: filter.type == TransactionType.expense,
                  onTap: () => onFilterChanged(
                    filter.copyWith(type: TransactionType.expense),
                  ),
                ),
                const SizedBox(width: 8),
                _TypeChip(
                  label: 'Ingresos',
                  icon: Icons.arrow_upward_rounded,
                  color: AppTheme.success,
                  isSelected: filter.type == TransactionType.income,
                  onTap: () => onFilterChanged(
                    filter.copyWith(type: TransactionType.income),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isPeriodSelected(DateRangeType type) {
    final range = type.toDateRange();
    return filter.startDate?.day == range.start.day &&
        filter.startDate?.month == range.start.month &&
        filter.endDate?.day == range.end.day &&
        filter.endDate?.month == range.end.month;
  }

  void _selectPeriod(DateRangeType type) {
    final range = type.toDateRange();
    onFilterChanged(filter.copyWith(
      startDate: range.start,
      endDate: range.end,
    ));
  }
}

/// Chip de período
class _PeriodChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : colors.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

/// Chip de tipo de transacción
class _TypeChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? color;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    this.icon,
    this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final chipColor = color ?? AppTheme.primaryColor;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? chipColor.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? chipColor : colors.outlineVariant,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: isSelected ? chipColor : colors.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? chipColor : colors.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
