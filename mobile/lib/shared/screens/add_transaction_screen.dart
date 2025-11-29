import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../features/dashboard/providers/dashboard_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isExpense = true;
  final _titleController = TextEditingController();
  final _sourceController = TextEditingController();
  final _amountController = TextEditingController();
  String? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  bool _isRecurring = false;
  String _frequency = 'MONTHLY';
  
  @override
  void dispose() {
    _titleController.dispose();
    _sourceController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final categories = provider.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Transacción'),
        leading: IconButton(
          icon: const Icon(LucideIcons.x),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Toggle Type
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    label: Text('Gasto'),
                    icon: Icon(LucideIcons.trendingDown),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text('Ingreso'),
                    icon: Icon(LucideIcons.trendingUp),
                  ),
                ],
                selected: {_isExpense},
                onSelectionChanged: (Set<bool> newSelection) {
                  setState(() {
                    _isExpense = newSelection.first;
                    _selectedCategory = null; // Reset category on switch
                  });
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color>(
                    (Set<WidgetState> states) {
                      if (states.contains(WidgetState.selected)) {
                        return _isExpense ? Colors.red.shade100 : Colors.green.shade100;
                      }
                      return Colors.transparent;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Amount
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Monto',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Ingresa un monto';
                  if (double.tryParse(value) == null) return 'Monto inválido';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(LucideIcons.fileText),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Ingresa una descripción' : null,
              ),
              const SizedBox(height: 16),

              // Source (Only for Incomes)
              if (!_isExpense) ...[
                TextFormField(
                  controller: _sourceController,
                  decoration: const InputDecoration(
                    labelText: 'Fuente',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(LucideIcons.building2),
                  ),
                  validator: (value) =>
                      !_isExpense && (value == null || value.isEmpty) ? 'Ingresa la fuente' : null,
                ),
                const SizedBox(height: 16),
              ],

              // Category (Only for Expenses)
              if (_isExpense) ...[
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(LucideIcons.tag),
                  ),
                  items: categories.map<DropdownMenuItem<String>>((cat) {
                    return DropdownMenuItem(
                      value: cat.name,
                      child: Text(cat.name),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedCategory = value),
                  validator: (value) =>
                      _isExpense && value == null ? 'Selecciona una categoría' : null,
                ),
                const SizedBox(height: 16),
              ],

              // Date
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _selectedDate = picked);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(LucideIcons.calendar),
                  ),
                  child: Text(
                    "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Recurring Switch
              SwitchListTile(
                title: const Text('Transacción Recurrente'),
                subtitle: const Text('Se repetirá automáticamente'),
                value: _isRecurring,
                onChanged: (value) => setState(() => _isRecurring = value),
                secondary: const Icon(LucideIcons.repeat),
              ),
              
              // Frequency Selector (only if recurring)
              if (_isRecurring) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _frequency,
                  decoration: const InputDecoration(
                    labelText: 'Frecuencia',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(LucideIcons.clock),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'DAILY', child: Text('Diaria')),
                    DropdownMenuItem(value: 'WEEKLY', child: Text('Semanal')),
                    DropdownMenuItem(value: 'MONTHLY', child: Text('Mensual')),
                    DropdownMenuItem(value: 'YEARLY', child: Text('Anual')),
                  ],
                  onChanged: (value) => setState(() => _frequency = value!),
                ),
              ],
              const SizedBox(height: 32),

              // Submit Button
              FilledButton(
                onPressed: _isLoading ? null : _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: _isExpense ? Colors.red : Colors.green,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _isExpense ? 'Registrar Gasto' : 'Registrar Ingreso',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final provider = context.read<DashboardProvider>();
      final amount = double.parse(_amountController.text);
      final dateStr = _selectedDate.toIso8601String();

      if (_isExpense) {
        await provider.addExpense({
          'title': _titleController.text,
          'amount': amount,
          'category': _selectedCategory,
          'date': dateStr,
          'isRecurring': _isRecurring,
          'frequency': _isRecurring ? _frequency : null,
        });
      } else {
        await provider.addIncome({
          'title': _titleController.text,
          'amount': amount,
          'source': _sourceController.text,
          'date': dateStr,
          'isRecurring': _isRecurring,
          'frequency': _isRecurring ? _frequency : null,
        });
      }

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isExpense ? 'Gasto registrado' : 'Ingreso registrado')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
