import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/backup_service.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../providers/theme_provider.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  bool _busy = false;

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final expenseProvider = context.read<ExpenseProvider>();
      final categoryProvider = context.read<CategoryProvider>();
      final budgetProvider = context.read<BudgetProvider>();
      final themeProvider = context.read<ThemeProvider>();

      final payload = BackupPayload(
        expenses: expenseProvider.expenses,
        categories: categoryProvider.categories,
        dailyBudget: budgetProvider.daily,
        monthlyBudget: budgetProvider.monthly,
        yearlyBudget: budgetProvider.yearly,
        darkMode: themeProvider.isDarkMode,
      );

      final path = await BackupService.export(payload);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(path != null ? 'Backup saved to $path' : 'Export cancelled')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore from Backup'),
        content: const Text('This will replace all current expenses, categories and budgets. Continue?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Restore')),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      final payload = await BackupService.import();
      if (payload == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Import cancelled')));
        }
        return;
      }

      if (!mounted) return;
      await context.read<CategoryProvider>().replaceAll(payload.categories);
      if (!mounted) return;
      await context.read<ExpenseProvider>().restoreAll(payload.expenses);
      if (!mounted) return;
      final budgetProvider = context.read<BudgetProvider>();
      await budgetProvider.setDaily(payload.dailyBudget);
      if (!mounted) return;
      await budgetProvider.setMonthly(payload.monthlyBudget);
      if (!mounted) return;
      await budgetProvider.setYearly(payload.yearlyBudget);
      if (!mounted) return;
      await context.read<ThemeProvider>().setDarkMode(payload.darkMode);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Restore complete')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not read backup file')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Backup & Restore')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Everything is stored locally on your device. Export a JSON backup to keep a copy, '
                'or restore from a previously saved file.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.upload_outlined),
                  title: const Text('Export Backup'),
                  subtitle: const Text('Save expenses, categories & budgets as JSON'),
                  trailing: _busy ? const CircularProgressIndicator() : const Icon(Icons.chevron_right),
                  onTap: _busy ? null : _export,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('Restore Backup'),
                  subtitle: const Text('Import a JSON backup file'),
                  trailing: _busy ? const CircularProgressIndicator() : const Icon(Icons.chevron_right),
                  onTap: _busy ? null : _restore,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
