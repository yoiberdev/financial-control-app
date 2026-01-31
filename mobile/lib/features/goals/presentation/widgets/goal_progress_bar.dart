import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Barra de progreso animada para metas de ahorro
class GoalProgressBar extends StatelessWidget {
  final double progress; // 0.0 - 1.0
  final Color? color;
  final Color? backgroundColor;
  final double height;
  final bool showPercentage;
  final bool animated;

  const GoalProgressBar({
    super.key,
    required this.progress,
    this.color,
    this.backgroundColor,
    this.height = 12,
    this.showPercentage = false,
    this.animated = true,
  });

  @override
  Widget build(BuildContext context) {
    final progressColor = color ?? _getProgressColor(progress);
    final bgColor = backgroundColor ??
        Theme.of(context).colorScheme.surfaceContainerHighest;
    final clampedProgress = progress.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (showPercentage)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '${(clampedProgress * 100).round()}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: progressColor,
              ),
            ),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: Container(
            height: height,
            width: double.infinity,
            color: bgColor,
            child: Stack(
              children: [
                if (animated)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: clampedProgress),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return FractionallySizedBox(
                        widthFactor: value,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                progressColor,
                                progressColor.withValues(alpha: 0.8),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  )
                else
                  FractionallySizedBox(
                    widthFactor: clampedProgress,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            progressColor,
                            progressColor.withValues(alpha: 0.8),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Color _getProgressColor(double progress) {
    if (progress >= 1.0) return AppTheme.success;
    if (progress >= 0.75) return Colors.orange;
    if (progress >= 0.5) return AppTheme.primaryColor;
    return AppTheme.primaryLight;
  }
}

/// Barra de progreso circular para metas
class GoalCircularProgress extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? backgroundColor;
  final Widget? child;

  const GoalCircularProgress({
    super.key,
    required this.progress,
    this.size = 100,
    this.strokeWidth = 8,
    this.color,
    this.backgroundColor,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final progressColor = color ?? _getProgressColor(progress);
    final bgColor = backgroundColor ??
        Theme.of(context).colorScheme.surfaceContainerHighest;
    final clampedProgress = progress.clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: strokeWidth,
              backgroundColor: bgColor,
              valueColor: AlwaysStoppedAnimation(bgColor),
            ),
          ),
          // Progress circle
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: clampedProgress),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: strokeWidth,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation(progressColor),
                  strokeCap: StrokeCap.round,
                ),
              );
            },
          ),
          // Center content
          if (child != null) child!,
        ],
      ),
    );
  }

  Color _getProgressColor(double progress) {
    if (progress >= 1.0) return AppTheme.success;
    if (progress >= 0.75) return Colors.orange;
    if (progress >= 0.5) return AppTheme.primaryColor;
    return AppTheme.primaryLight;
  }
}
