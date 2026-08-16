import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';

import '../models/category_model.dart';
import '../models/expense_model.dart';

class BackupPayload {
  final List<ExpenseModel> expenses;
  final List<CategoryModel> categories;
  final double dailyBudget;
  final double monthlyBudget;
  final double yearlyBudget;
  final bool darkMode;

  const BackupPayload({
    required this.expenses,
    required this.categories,
    required this.dailyBudget,
    required this.monthlyBudget,
    required this.yearlyBudget,
    required this.darkMode,
  });

  Map<String, dynamic> toJson() => {
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'expenses': expenses.map((e) => e.toMap()).toList(),
        'categories': categories.map((c) => c.toMap()).toList(),
        'budgets': {
          'daily': dailyBudget,
          'monthly': monthlyBudget,
          'yearly': yearlyBudget,
        },
        'darkMode': darkMode,
      };

  static BackupPayload fromJson(Map<String, dynamic> json) {
    final expensesJson = (json['expenses'] as List? ?? []).cast<Map<String, dynamic>>();
    final categoriesJson = (json['categories'] as List? ?? []).cast<Map<String, dynamic>>();
    final budgets = (json['budgets'] as Map?)?.cast<String, dynamic>() ?? {};

    return BackupPayload(
      expenses: expensesJson.map(ExpenseModel.fromMap).toList(),
      categories: categoriesJson.map(CategoryModel.fromMap).toList(),
      dailyBudget: (budgets['daily'] as num?)?.toDouble() ?? 1000,
      monthlyBudget: (budgets['monthly'] as num?)?.toDouble() ?? 25000,
      yearlyBudget: (budgets['yearly'] as num?)?.toDouble() ?? 300000,
      darkMode: json['darkMode'] as bool? ?? false,
    );
  }
}

class BackupService {
  BackupService._();

  static Future<String?> export(BackupPayload payload) async {
    final jsonString = const JsonEncoder.withIndent('  ').convert(payload.toJson());
    final fileName = 'hisab_backup_${DateTime.now().millisecondsSinceEpoch}.json';
    final path = await FilePicker.saveFile(
      fileName: fileName,
      bytes: utf8.encode(jsonString),
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    return path;
  }

  static Future<BackupPayload?> import() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.isEmpty) return null;

    final picked = result.files.single;
    String? content;
    if (picked.bytes != null) {
      content = utf8.decode(picked.bytes!);
    } else if (picked.path != null) {
      content = await File(picked.path!).readAsString();
    }
    if (content == null) return null;

    final json = jsonDecode(content) as Map<String, dynamic>;
    return BackupPayload.fromJson(json);
  }
}
