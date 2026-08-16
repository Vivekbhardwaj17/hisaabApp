import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/budget_provider.dart';

class BudgetSettingsScreen extends StatefulWidget {
  const BudgetSettingsScreen({super.key});

  @override
  State<BudgetSettingsScreen> createState() => _BudgetSettingsScreenState();
}

class _BudgetSettingsScreenState extends State<BudgetSettingsScreen> {
  late final TextEditingController _daily;
  late final TextEditingController _monthly;
  late final TextEditingController _yearly;

  @override
  void initState() {
    super.initState();
    final budget = context.read<BudgetProvider>();
    _daily = TextEditingController(text: budget.daily.toStringAsFixed(0));
    _monthly = TextEditingController(text: budget.monthly.toStringAsFixed(0));
    _yearly = TextEditingController(text: budget.yearly.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _daily.dispose();
    _monthly.dispose();
    _yearly.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final budget = context.read<BudgetProvider>();
    await budget.setDaily(double.tryParse(_daily.text) ?? budget.daily);
    await budget.setMonthly(double.tryParse(_monthly.text) ?? budget.monthly);
    await budget.setYearly(double.tryParse(_yearly.text) ?? budget.yearly);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Budget limits saved')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budget Limits')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: _daily,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Daily Budget', prefixText: '₹ '),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _monthly,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monthly Budget', prefixText: '₹ '),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _yearly,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Yearly Budget', prefixText: '₹ '),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
