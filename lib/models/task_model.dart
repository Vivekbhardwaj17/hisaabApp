import 'package:flutter/material.dart';

enum TaskPriority {
  low,
  medium,
  high;

  String get label => switch (this) {
        TaskPriority.low => 'Low',
        TaskPriority.medium => 'Medium',
        TaskPriority.high => 'High',
      };

  Color get color => switch (this) {
        TaskPriority.low => const Color(0xFF2ECC71),
        TaskPriority.medium => const Color(0xFFFFA726),
        TaskPriority.high => const Color(0xFFEF5350),
      };

  static TaskPriority fromName(String name) => TaskPriority.values.firstWhere(
        (p) => p.name == name,
        orElse: () => TaskPriority.medium,
      );
}

enum TaskRecurrence {
  none,
  daily,
  weekly;

  String get label => switch (this) {
        TaskRecurrence.none => 'Does not repeat',
        TaskRecurrence.daily => 'Every day',
        TaskRecurrence.weekly => 'Weekly',
      };

  static TaskRecurrence fromName(String name) => TaskRecurrence.values.firstWhere(
        (r) => r.name == name,
        orElse: () => TaskRecurrence.none,
      );
}

const List<String> taskCategories = ['Work', 'Personal', 'Health', 'Study', 'Errands', 'Other'];

class TaskModel {
  final int? id;
  final String title;
  final String description;
  final String category;
  final TaskPriority priority;
  final DateTime startTime;
  final int durationMinutes;
  final TaskRecurrence recurrence;
  final List<int> recurrenceDays; // 1=Mon .. 7=Sun, used when recurrence == weekly
  final bool isDone;
  final DateTime createdAt;

  const TaskModel({
    this.id,
    required this.title,
    this.description = '',
    this.category = 'Other',
    this.priority = TaskPriority.medium,
    required this.startTime,
    this.durationMinutes = 30,
    this.recurrence = TaskRecurrence.none,
    this.recurrenceDays = const [],
    this.isDone = false,
    required this.createdAt,
  });

  DateTime get endTime => startTime.add(Duration(minutes: durationMinutes));

  TaskModel copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    TaskPriority? priority,
    DateTime? startTime,
    int? durationMinutes,
    TaskRecurrence? recurrence,
    List<int>? recurrenceDays,
    bool? isDone,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      recurrence: recurrence ?? this.recurrence,
      recurrenceDays: recurrenceDays ?? this.recurrenceDays,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority.name,
      'startTime': startTime.toIso8601String(),
      'durationMinutes': durationMinutes,
      'recurrence': recurrence.name,
      'recurrenceDays': recurrenceDays.join(','),
      'isDone': isDone ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    final daysStr = map['recurrenceDays'] as String? ?? '';
    return TaskModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? 'Other',
      priority: TaskPriority.fromName(map['priority'] as String? ?? 'medium'),
      startTime: DateTime.parse(map['startTime'] as String),
      durationMinutes: map['durationMinutes'] as int? ?? 30,
      recurrence: TaskRecurrence.fromName(map['recurrence'] as String? ?? 'none'),
      recurrenceDays:
          daysStr.isEmpty ? const [] : daysStr.split(',').map(int.parse).toList(),
      isDone: (map['isDone'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
