import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/enums.dart';
import '../../domain/entities/budget.dart';
import '../../domain/usecases/create_budget.dart';
import '../../domain/usecases/update_budget.dart';
import '../providers/budget_providers.dart';

/// Bottom sheet para crear o editar un presupuesto
class CreateBudgetSheet extends ConsumerStatefulWidget {
  final Budget? budget;

  const CreateBudgetSheet({super.key, this.budget});

  @override
  ConsumerState<CreateBudgetSheet> createState() => _CreateBudgetSheetState();
}

class _CreateBudgetSheetState extends ConsumerState<CreateBudgetSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _limitController;
  late TextEditingController _categoryController;
  BudgetPeriod _selectedPeriod = BudgetPeriod.monthly;

  bool get isEditing => widget.budget != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.budget?.name ?? '');
    _limitController = TextEditingController(
      text: widget.budget != null ? widget.budget!.limit.toStringAsFixed(2) : '',
    );
    _categoryController = TextEditingController(text: widget.budget?.categoryId ?? '');
    _selectedPeriod = widget.budget?.period ?? BudgetPeriod.monthly;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final state = ref.watch(budgetNotifierProvider);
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
          child: Form(
            key: _formKey,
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
                      isEditing ? 'Editar Presupuesto' : 'Nuevo Presupuesto',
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
                const SizedBox(height: 20),

                // Nombre
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del presupuesto',
                    hintText: 'Ej: Gastos de comida',
                    prefixIcon: Icon(Icons.edit_rounded),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'El nombre es requerido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Límite
                TextFormField(
                  controller: _limitController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Límite de gasto',
                    hintText: '0.00',
                    prefixText: '\$ ',
                    prefixIcon: Icon(Icons.attach_money_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'El límite es requerido';
                    }
                    final amount = double.tryParse(value.replaceAll(',', '.'));
                    if (amount == null || amount <= 0) {
                      return 'Ingresa un monto válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Categoría (opcional)
                TextFormField(
                  controller: _categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Categoría (opcional)',
                    hintText: 'Ej: comida, transporte...',
                    prefixIcon: Icon(Icons.category_rounded),
                    helperText: 'Déjalo vacío para presupuesto general',
                  ),
                  textCapitalization: TextCapitalization.none,
                ),
                const SizedBox(height: 20),

                // Período
                Text(
                  'Período',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: BudgetPeriod.values.map((period) {
                    final isSelected = _selectedPeriod == period;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: period != BudgetPeriod.values.last ? 8.0 : 0,
                        ),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedPeriod = period),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : colors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              period.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isSelected ? Colors.white : colors.onSurface,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Botón crear/editar
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: state.isLoading ? null : _submit,
                    child: state.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(isEditing ? 'GUARDAR CAMBIOS' : 'CREAR PRESUPUESTO'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final limit = double.parse(
      _limitController.text.replaceAll(',', '.'),
    );
    final categoryId = _categoryController.text.trim().isEmpty
        ? null
        : _categoryController.text.trim().toLowerCase();

    bool success;

    if (isEditing) {
      final params = UpdateBudgetParams(
        id: widget.budget!.id,
        name: _nameController.text.trim(),
        limit: limit,
        categoryId: categoryId,
        period: _selectedPeriod,
      );
      success = await ref.read(budgetNotifierProvider.notifier).update(params);
    } else {
      final params = CreateBudgetParams(
        name: _nameController.text.trim(),
        limit: limit,
        categoryId: categoryId,
        period: _selectedPeriod,
      );
      success = await ref.read(budgetNotifierProvider.notifier).create(params);
    }

    if (success && mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing ? 'Presupuesto actualizado' : 'Presupuesto creado exitosamente',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
