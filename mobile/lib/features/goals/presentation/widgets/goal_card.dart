import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions/extensions.dart';
import '../../domain/entities/goal.dart';
import 'goal_progress_bar.dart';

/// Tarjeta de meta de ahorro con progreso visual
class GoalCard extends StatelessWidget {
  final Goal goal;
  final VoidCallback? onTap;
  final VoidCallback? onDeposit;
  final VoidCallback? onWithdraw;

  const GoalCard({
    super.key,
    required this.goal,
    this.onTap,
    this.onDeposit,
    this.onWithdraw,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: icono, nombre y estado
              Row(
                children: [
                  _GoalIcon(goal: goal),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        if (goal.description != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            goal.description!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.textSecondaryLight,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  _StatusBadge(status: goal.status),
                ],
              ),

              const SizedBox(height: 16),

              // Barra de progreso
              GoalProgressBar(
                progress: goal.progress,
                color: goal.color,
                height: 10,
              ),

              const SizedBox(height: 12),

              // Montos
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.currentAmount.toCurrency(),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: goal.color,
                            ),
                      ),
                      Text(
                        'de ${goal.targetAmount.toCurrency()}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondaryLight,
                            ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${goal.progressPercent}%',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (goal.remainingAmount > 0)
                        Text(
                          'Faltan ${goal.remainingAmount.toCurrency()}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.textSecondaryLight,
                              ),
                        ),
                    ],
                  ),
                ],
              ),

              // Info de fecha límite
              if (goal.deadline != null) ...[
                const SizedBox(height: 12),
                _DeadlineInfo(goal: goal),
              ],

              // Botones de acción
              if (onDeposit != null || onWithdraw != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (onDeposit != null && !goal.hasReachedTarget)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onDeposit,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Depositar'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.success,
                            side: const BorderSide(color: AppTheme.success),
                          ),
                        ),
                      ),
                    if (onDeposit != null && onWithdraw != null && !goal.hasReachedTarget)
                      const SizedBox(width: 12),
                    if (onWithdraw != null && goal.currentAmount > 0)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onWithdraw,
                          icon: const Icon(Icons.remove_rounded, size: 18),
                          label: const Text('Retirar'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.error,
                            side: const BorderSide(color: AppTheme.error),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Icono de la meta
class _GoalIcon extends StatelessWidget {
  final Goal goal;

  const _GoalIcon({required this.goal});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: goal.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        goal.icon,
        color: goal.color,
        size: 24,
      ),
    );
  }
}

/// Badge de estado
class _StatusBadge extends StatelessWidget {
  final GoalStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == GoalStatus.inProgress || status == GoalStatus.notStarted) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == GoalStatus.completed)
            Icon(Icons.check_circle_rounded, size: 14, color: status.color),
          if (status == GoalStatus.overdue)
            Icon(Icons.warning_rounded, size: 14, color: status.color),
          if (status == GoalStatus.almostThere)
            Icon(Icons.trending_up_rounded, size: 14, color: status.color),
          const SizedBox(width: 4),
          Text(
            status.displayName,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Información de fecha límite
class _DeadlineInfo extends StatelessWidget {
  final Goal goal;

  const _DeadlineInfo({required this.goal});

  @override
  Widget build(BuildContext context) {
    final daysRemaining = goal.daysRemaining;
    final isOverdue = goal.isOverdue;

    return Row(
      children: [
        Icon(
          Icons.calendar_today_rounded,
          size: 14,
          color: isOverdue ? AppTheme.error : AppTheme.textSecondaryLight,
        ),
        const SizedBox(width: 6),
        Text(
          isOverdue
              ? 'Vencida'
              : daysRemaining == 0
                  ? 'Vence hoy'
                  : daysRemaining == 1
                      ? 'Vence mañana'
                      : 'Faltan $daysRemaining días',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isOverdue ? AppTheme.error : AppTheme.textSecondaryLight,
                fontWeight: isOverdue ? FontWeight.w600 : null,
              ),
        ),
        const SizedBox(width: 8),
        Text(
          goal.deadline!.shortFormat,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondaryLight,
              ),
        ),
      ],
    );
  }
}

/// Tarjeta compacta para mostrar en el home
class GoalCardCompact extends StatelessWidget {
  final Goal goal;
  final VoidCallback? onTap;

  const GoalCardCompact({
    super.key,
    required this.goal,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              GoalCircularProgress(
                progress: goal.progress,
                size: 50,
                strokeWidth: 5,
                color: goal.color,
                child: Text(
                  '${goal.progressPercent}%',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${goal.currentAmount.toCurrency()} de ${goal.targetAmount.toCurrency()}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondaryLight,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
