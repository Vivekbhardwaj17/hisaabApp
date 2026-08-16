import 'package:flutter/material.dart';

import '../../core/notification_service.dart';
import '../../repositories/settings_repository.dart';

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() => _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState extends State<NotificationsSettingsScreen> {
  final _repo = SettingsRepository();
  bool _dailyReminder = false;
  bool _budgetAlerts = true;
  bool _monthlyReminder = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _dailyReminder = await _repo.getDailyReminder();
    _budgetAlerts = await _repo.getBudgetAlerts();
    _monthlyReminder = await _repo.getMonthlyReminder();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Daily Reminder'),
                          subtitle: const Text("Did you forget to record today's expenses?"),
                          value: _dailyReminder,
                          onChanged: (v) async {
                            setState(() => _dailyReminder = v);
                            await _repo.setDailyReminder(v);
                            if (v) {
                              await NotificationService.instance.scheduleDailyReminder();
                            } else {
                              await NotificationService.instance.cancelDailyReminder();
                            }
                          },
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          title: const Text('Budget Exceeded Alerts'),
                          subtitle: const Text("Notify when today's budget is exceeded"),
                          value: _budgetAlerts,
                          onChanged: (v) async {
                            setState(() => _budgetAlerts = v);
                            await _repo.setBudgetAlerts(v);
                          },
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          title: const Text('Monthly Reminder'),
                          subtitle: const Text('Only ₹X remaining this month'),
                          value: _monthlyReminder,
                          onChanged: (v) async {
                            setState(() => _monthlyReminder = v);
                            await _repo.setMonthlyReminder(v);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
