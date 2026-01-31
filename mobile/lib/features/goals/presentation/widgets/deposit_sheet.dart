import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions/extensions.dart';
import '../../domain/entities/goal.dart';
import '../../domain/usecases/deposit_to_goal.dart';
import '../../domain/usecases/withdraw_from_goal.dart';
import '../providers/goals_provider.dart';
import 'goal_progress_bar.dart';

/// Tipo de operación en el sheet
enum DepositSheetType { deposit, withdraw }

/// Bottom sheet para depositar o retirar de una meta
class DepositSheet extends ConsumerStatefulWidget {
  final Goal goal;
  final DepositSheetType type;

  const DepositSheet({
    super.key,
    required this.goal,
    required this.type,
  });

  @override
  ConsumerState<DepositSheet> createState() => _DepositSheetState();
}

class _DepositSheetState extends ConsumerState<DepositSheet> {
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  double _amount = 0;

  bool get isDeposit => widget.type == DepositSheetType.deposit;
  double get maxAmount => isDeposit
      ? widget.goal.remainingAmount
      : widget.goal.currentAmount;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _noteController = TextEditingController();
    _amountController.addListener(_onAmountChanged);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onAmountChanged() {
    final value = double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0;
    setState(() => _amount = value);
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final state = ref.watch(goalNotifierProvider);
    final newProgress = _calculateNewProgress();

    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Título
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isDeposit ? 'Depositar' : 'Retirar',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),

              // Info de la meta
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.goal.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(widget.goal.icon, color: widget.goal.color),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.goal.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${widget.goal.currentAmount.toCurrency()} de ${widget.goal.targetAmount.toCurrency()}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${widget.goal.progressPercent}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: widget.goal.color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Monto sobre superficie clara
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                      ],
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: isDeposit ? AppTheme.success : AppTheme.error,
                      ),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        prefixText: '\$ ',
                        prefixStyle: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: isDeposit ? AppTheme.success : AppTheme.error,
                        ),
                        hintText: '0.00',
                        hintStyle: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: (isDeposit ? AppTheme.success : AppTheme.error)
                              .withValues(alpha: 0.3),
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                      ),
                    ),
                    Text(
                      isDeposit
                          ? 'Máximo: ${maxAmount.toCurrency()}'
                          : 'Disponible: ${maxAmount.toCurrency()}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Sugerencias de monto
              _AmountSuggestions(
                maxAmount: maxAmount,
                onAmountSelected: (amount) {
                  _amountController.text = amount.toStringAsFixed(2);
                },
              ),
              const SizedBox(height: 20),

              // Preview del progreso
              if (_amount > 0) ...[
                Text(
                  'Progreso después de la operación',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: GoalProgressBar(
                        progress: newProgress,
                        color: widget.goal.color,
                        height: 8,
                        animated: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${(newProgress * 100).round()}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: widget.goal.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],

              // Nota opcional
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Nota (opcional)',
                  hintText: 'Agregar una nota...',
                  prefixIcon: const Icon(Icons.notes_rounded),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Botón de acción
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _amount > 0 && _amount <= maxAmount && !state.isLoading
                      ? _submit
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDeposit ? AppTheme.success : AppTheme.error,
                  ),
                  child: state.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isDeposit ? 'DEPOSITAR' : 'RETIRAR',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  double _calculateNewProgress() {
    final newAmount = isDeposit
        ? widget.goal.currentAmount + _amount
        : widget.goal.currentAmount - _amount;
    return (newAmount / widget.goal.targetAmount).clamp(0.0, 1.0);
  }

  Future<void> _submit() async {
    final notifier = ref.read(goalNotifierProvider.notifier);
    final note = _noteController.text.trim().isEmpty
        ? null
        : _noteController.text.trim();

    bool success;
    if (isDeposit) {
      success = await notifier.deposit(DepositToGoalParams(
        goalId: widget.goal.id,
        amount: _amount,
        note: note,
      ));
    } else {
      success = await notifier.withdraw(WithdrawFromGoalParams(
        goalId: widget.goal.id,
        amount: _amount,
        note: note,
      ));
    }

    if (success && mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isDeposit
                ? 'Depósito realizado exitosamente'
                : 'Retiro realizado exitosamente',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isDeposit ? AppTheme.success : null,
        ),
      );
    }
  }
}

/// Sugerencias de montos rápidos
class _AmountSuggestions extends StatelessWidget {
  final double maxAmount;
  final ValueChanged<double> onAmountSelected;

  const _AmountSuggestions({
    required this.maxAmount,
    required this.onAmountSelected,
  });

  @override
  Widget build(BuildContext context) {
    final suggestions = _generateSuggestions();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: suggestions.map((amount) {
        return OutlinedButton(
          onPressed: () => onAmountSelected(amount),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppTheme.primaryColor),
            foregroundColor: AppTheme.primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(amount.toCurrency()),
        );
      }).toList(),
    );
  }

  List<double> _generateSuggestions() {
    if (maxAmount <= 0) return [];

    final suggestions = <double>[];

    // Sugerencias basadas en el máximo
    if (maxAmount >= 100) suggestions.add(100);
    if (maxAmount >= 500) suggestions.add(500);
    if (maxAmount >= 1000) suggestions.add(1000);

    // 25%, 50%, 100% del máximo
    final quarter = (maxAmount * 0.25).roundToDouble();
    final half = (maxAmount * 0.5).roundToDouble();

    if (quarter >= 10 && !suggestions.contains(quarter)) {
      suggestions.add(quarter);
    }
    if (half >= 10 && !suggestions.contains(half)) {
      suggestions.add(half);
    }
    if (!suggestions.contains(maxAmount)) {
      suggestions.add(maxAmount);
    }

    suggestions.sort();
    return suggestions.take(4).toList();
  }
}
