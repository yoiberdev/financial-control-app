import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/utils/formatters.dart';
import '../providers/app_providers.dart';

class DateFilter extends ConsumerWidget {
  const DateFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(LucideIcons.chevronLeft, size: 20),
            onPressed: selectedDate == null
                ? null
                : () {
                    ref.read(selectedDateProvider.notifier).state = DateTime(
                      selectedDate.year,
                      selectedDate.month - 1,
                    );
                  },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
          GestureDetector(
            onTap: () => _showMonthYearPicker(context, ref, selectedDate),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                selectedDate != null
                    ? Formatters.formatMonthYear(selectedDate)
                    : 'Todo el historial',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: colors.onSurface,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(LucideIcons.chevronRight, size: 20),
            onPressed: selectedDate == null
                ? null
                : () {
                    ref.read(selectedDateProvider.notifier).state = DateTime(
                      selectedDate.year,
                      selectedDate.month + 1,
                    );
                  },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
          if (selectedDate != null) ...[
            const SizedBox(width: 4),
            IconButton(
              icon: Icon(
                LucideIcons.x,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
              onPressed: () {
                ref.read(selectedDateProvider.notifier).state = null;
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              tooltip: 'Ver todo el historial',
            ),
          ],
        ],
      ),
    );
  }

  void _showMonthYearPicker(
    BuildContext context,
    WidgetRef ref,
    DateTime? currentDate,
  ) async {
    final now = DateTime.now();
    final selected = currentDate ?? now;

    final result = await showDatePicker(
      context: context,
      initialDate: selected,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5, 12),
      initialDatePickerMode: DatePickerMode.year,
    );

    if (result != null) {
      ref.read(selectedDateProvider.notifier).state = DateTime(
        result.year,
        result.month,
      );
    }
  }
}
