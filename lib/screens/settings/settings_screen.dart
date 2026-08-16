import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final authProvider = context.watch<AuthProvider>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          Text('Settings', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _sectionCard([
            SwitchListTile(
              title: const Text('Dark Mode'),
              secondary: const Icon(Icons.dark_mode_outlined),
              value: themeProvider.isDarkMode,
              onChanged: (v) => themeProvider.setDarkMode(v),
            ),
            const Divider(height: 1),
            SwitchListTile(
              title: const Text('Auto Login'),
              subtitle: const Text('Skip PIN entry on launch'),
              secondary: const Icon(Icons.login),
              value: authProvider.autoLogin,
              onChanged: (v) => authProvider.setAutoLogin(v),
            ),
          ]),
          const SizedBox(height: 16),
          _sectionCard([
            _tile(context, Icons.lock_outline, 'Password', 'Change your PIN', () => context.push('/settings/password')),
            const Divider(height: 1),
            _tile(context, Icons.account_balance_wallet_outlined, 'Budget Limits', 'Daily, monthly & yearly',
                () => context.push('/settings/budget')),
            const Divider(height: 1),
            _tile(context, Icons.category_outlined, 'Categories', 'Add, edit or remove categories',
                () => context.push('/settings/categories')),
            const Divider(height: 1),
            _tile(context, Icons.payments_outlined, 'Payment Methods', 'View available methods',
                () => context.push('/settings/payment-methods')),
          ]),
          const SizedBox(height: 16),
          _sectionCard([
            _tile(context, Icons.notifications_outlined, 'Notifications', 'Reminders & alerts',
                () => context.push('/settings/notifications')),
            const Divider(height: 1),
            _tile(context, Icons.upload_file_outlined, 'Backup & Restore', 'Export or import your data',
                () => context.push('/settings/backup')),
          ]),
          const SizedBox(height: 16),
          _sectionCard([
            _tile(context, Icons.info_outline, 'About', 'Version & app info', () => context.push('/settings/about')),
          ]),
        ],
      ),
    );
  }

  Widget _sectionCard(List<Widget> children) {
    return Card(child: Column(children: children));
  }

  Widget _tile(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
