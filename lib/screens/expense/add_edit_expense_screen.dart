import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/notification_service.dart';
import '../../models/expense_model.dart';
import '../../models/payment_method.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../repositories/settings_repository.dart';
import '../../utils/budget_status.dart';
import '../../utils/formatters.dart';
import '../../utils/location_helper.dart';

class AddEditExpenseScreen extends StatefulWidget {
  final ExpenseModel? existing;

  const AddEditExpenseScreen({super.key, this.existing});

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();

  String? _category;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  DateTime _date = DateTime.now();
  bool _saving = false;

  double? _lat;
  double? _lng;
  bool _locatingPosition = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _amountController.text = e.amount % 1 == 0 ? e.amount.toInt().toString() : e.amount.toString();
      _descriptionController.text = e.description;
      _notesController.text = e.notes;
      _category = e.category;
      _paymentMethod = PaymentMethodX.fromLabel(e.paymentMethod);
      _date = e.expenseDate;
      _lat = e.lat;
      _lng = e.lng;
    } else {
      _captureLocation(silent: true);
    }
  }

  Future<void> _captureLocation({bool silent = false}) async {
    setState(() => _locatingPosition = true);
    final position = await LocationHelper.getCurrentPosition(context, silent: silent);
    if (!mounted) return;
    setState(() {
      _locatingPosition = false;
      if (position != null) {
        _lat = position.latitude;
        _lng = position.longitude;
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _date = DateTime(picked.year, picked.month, picked.day, _date.hour, _date.minute));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _category == null) {
      if (_category == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a category')),
        );
      }
      return;
    }

    setState(() => _saving = true);
    final amount = double.parse(_amountController.text);
    final provider = context.read<ExpenseProvider>();

    if (_isEditing) {
      await provider.updateExpense(
        widget.existing!.copyWith(
          amount: amount,
          category: _category,
          paymentMethod: _paymentMethod.label,
          description: _descriptionController.text.trim(),
          notes: _notesController.text.trim(),
          expenseDate: _date,
          lat: _lat,
          lng: _lng,
        ),
      );
    } else {
      final now = DateTime.now();
      await provider.addExpense(
        ExpenseModel(
          amount: amount,
          category: _category!,
          paymentMethod: _paymentMethod.label,
          description: _descriptionController.text.trim(),
          notes: _notesController.text.trim(),
          expenseDate: _date,
          createdAt: now,
          lat: _lat,
          lng: _lng,
        ),
      );
      if (mounted) await _maybeAlertBudgetExceeded();
    }

    if (mounted) context.pop();
  }

  Future<void> _maybeAlertBudgetExceeded() async {
    final alertsEnabled = await SettingsRepository().getBudgetAlerts();
    if (!alertsEnabled || !mounted) return;

    final dailyBudget = context.read<BudgetProvider>().daily;
    final todayTotal = context.read<ExpenseProvider>().todayTotal;
    final progress = BudgetProgress(spent: todayTotal, limit: dailyBudget);
    final message = progress.exceededMessage("today's");
    if (message != null) {
      await NotificationService.instance.showBudgetExceeded(message);
    }
  }

  Widget _buildLocationStatus(BuildContext context) {
    final hasLocation = _lat != null && _lng != null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: _locatingPosition
          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(
              hasLocation ? Icons.location_on_outlined : Icons.location_off_outlined,
              color: hasLocation ? Theme.of(context).colorScheme.primary : Colors.grey,
            ),
      title: Text(
        _locatingPosition
            ? 'Fetching location…'
            : hasLocation
                ? 'Location captured'
                : 'Location not captured',
      ),
      trailing: TextButton(
        onPressed: _locatingPosition ? null : () => _captureLocation(),
        child: Text(hasLocation ? 'Update' : 'Retry'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryProvider>().categories;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Expense' : 'Add Expense')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: IntrinsicWidth(
                  child: TextFormField(
                    controller: _amountController,
                    autofocus: !_isEditing,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      prefixText: '₹ ',
                      prefixStyle: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                      border: InputBorder.none,
                      hintText: '0',
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Enter an amount';
                      final parsed = double.tryParse(v);
                      if (parsed == null || parsed <= 0) return 'Enter a valid amount';
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: categories
                    .map((c) => DropdownMenuItem(
                          value: c.name,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(c.iconData, color: c.colorValue, size: 18),
                              const SizedBox(width: 8),
                              Text(c.name),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _category = v),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PaymentMethod>(
                initialValue: _paymentMethod,
                decoration: const InputDecoration(labelText: 'Payment Method'),
                items: PaymentMethod.values
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(m.icon, size: 18),
                              const SizedBox(width: 8),
                              Text(m.label),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _paymentMethod = v!),
              ),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Date'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(Formatters.dayMonthYear(_date)),
                      const Icon(Icons.calendar_today_outlined, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              _buildLocationStatus(context),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(_isEditing ? 'Save Changes' : 'Save Expense'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
