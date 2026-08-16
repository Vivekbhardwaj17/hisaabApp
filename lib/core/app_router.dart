import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../screens/analytics/analytics_screen.dart';
import '../screens/calendar/calendar_screen.dart';
import '../screens/dashboard/dashboard_shell.dart';
import '../screens/expense/add_edit_expense_screen.dart';
import '../screens/expense/expense_detail_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/hub/hub_screen.dart';
import '../screens/login/password_screen.dart';
import '../screens/login/setup_password_screen.dart';
import '../screens/login/splash_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/settings/about_screen.dart';
import '../screens/settings/backup_restore_screen.dart';
import '../screens/settings/budget_settings_screen.dart';
import '../screens/settings/categories_settings_screen.dart';
import '../screens/settings/change_password_screen.dart';
import '../screens/settings/notifications_settings_screen.dart';
import '../screens/settings/payment_methods_settings_screen.dart';
import '../screens/settings/saved_places_settings_screen.dart';
import '../screens/tasks/task_list_screen.dart';
import '../screens/timetable/timetable_screen.dart';

Widget _withAppBar(String title, Widget child) {
  return Scaffold(appBar: AppBar(title: Text(title)), body: SafeArea(child: child));
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/setup-password', builder: (context, state) => const SetupPasswordScreen()),
    GoRoute(path: '/password', builder: (context, state) => const PasswordScreen()),
    GoRoute(path: '/hub', builder: (context, state) => const HubScreen()),
    GoRoute(path: '/dashboard', builder: (context, state) => const DashboardShell()),
    GoRoute(
      path: '/locations',
      builder: (context, state) => SavedPlacesSettingsScreen(sharedText: state.extra as String?),
    ),
    GoRoute(path: '/tasks', builder: (context, state) => const TaskListScreen()),
    GoRoute(path: '/timetable', builder: (context, state) => const TimetableScreen()),
    GoRoute(
      path: '/add-expense',
      builder: (context, state) => AddEditExpenseScreen(existing: state.extra as ExpenseModel?),
    ),
    GoRoute(
      path: '/expense/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        final matches = context.read<ExpenseProvider>().expenses.where((e) => e.id == id);
        final expense = matches.isEmpty ? null : matches.first;
        if (expense == null) {
          return const Scaffold(body: Center(child: Text('Expense not found')));
        }
        return ExpenseDetailScreen(expense: expense);
      },
    ),
    GoRoute(path: '/search', builder: (context, state) => const SearchScreen()),
    GoRoute(path: '/history', builder: (context, state) => _withAppBar('History', const HistoryScreen())),
    GoRoute(path: '/analytics', builder: (context, state) => _withAppBar('Analytics', const AnalyticsScreen())),
    GoRoute(path: '/calendar', builder: (context, state) => _withAppBar('Calendar', const CalendarScreen())),
    GoRoute(
      path: '/settings/password',
      builder: (context, state) => const ChangePasswordScreen(),
    ),
    GoRoute(
      path: '/settings/budget',
      builder: (context, state) => const BudgetSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/categories',
      builder: (context, state) => const CategoriesSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/payment-methods',
      builder: (context, state) => const PaymentMethodsSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/notifications',
      builder: (context, state) => const NotificationsSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/backup',
      builder: (context, state) => const BackupRestoreScreen(),
    ),
    GoRoute(
      path: '/settings/about',
      builder: (context, state) => const AboutScreen(),
    ),
  ],
);
