import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';

const _weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _durationOptions = [15, 30, 45, 60, 90, 120];

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<TaskProvider>().load());
  }

  Future<void> _openEditor(BuildContext context, {TaskModel? existing}) async {
    final titleController = TextEditingController(text: existing?.title ?? '');
    final descriptionController = TextEditingController(text: existing?.description ?? '');
    String category = existing?.category ?? taskCategories.first;
    TaskPriority priority = existing?.priority ?? TaskPriority.medium;
    DateTime date = existing?.startTime ?? DateTime.now();
    TimeOfDay time = TimeOfDay.fromDateTime(existing?.startTime ?? DateTime.now());
    int duration = existing?.durationMinutes ?? 30;
    TaskRecurrence recurrence = existing?.recurrence ?? TaskRecurrence.none;
    List<int> recurrenceDays = List.of(existing?.recurrenceDays ?? const []);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: 20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existing == null ? 'Add Task' : 'Edit Task',
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleController,
                      autofocus: existing == null,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(labelText: 'Description (optional)'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: taskCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setSheetState(() => category = v!),
                    ),
                    const SizedBox(height: 16),
                    Text('Priority', style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Colors.grey)),
                    const SizedBox(height: 8),
                    SegmentedButton<TaskPriority>(
                      segments: TaskPriority.values
                          .map((p) => ButtonSegment(value: p, label: Text(p.label)))
                          .toList(),
                      selected: {priority},
                      onSelectionChanged: (s) => setSheetState(() => priority = s.first),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: date,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) setSheetState(() => date = picked);
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(labelText: 'Date'),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(Formatters.dayMonthYear(date)),
                                  const Icon(Icons.calendar_today_outlined, size: 18),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                              final picked = await showTimePicker(context: ctx, initialTime: time);
                              if (picked != null) setSheetState(() => time = picked);
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(labelText: 'Time'),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(time.format(ctx)),
                                  const Icon(Icons.access_time_outlined, size: 18),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: _durationOptions.contains(duration) ? duration : _durationOptions.first,
                      decoration: const InputDecoration(labelText: 'Duration'),
                      items: _durationOptions
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(m < 60 ? '$m min' : '${(m / 60).toStringAsFixed(m % 60 == 0 ? 0 : 1)} hr'),
                              ))
                          .toList(),
                      onChanged: (v) => setSheetState(() => duration = v!),
                    ),
                    const SizedBox(height: 16),
                    Text('Repeat', style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Colors.grey)),
                    const SizedBox(height: 8),
                    SegmentedButton<TaskRecurrence>(
                      segments: TaskRecurrence.values
                          .map((r) => ButtonSegment(value: r, label: Text(r.label)))
                          .toList(),
                      selected: {recurrence},
                      onSelectionChanged: (s) => setSheetState(() => recurrence = s.first),
                    ),
                    if (recurrence == TaskRecurrence.weekly) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: List.generate(7, (i) {
                          final weekday = i + 1;
                          final selected = recurrenceDays.contains(weekday);
                          return FilterChip(
                            label: Text(_weekdayLabels[i]),
                            selected: selected,
                            onSelected: (v) => setSheetState(() {
                              if (v) {
                                recurrenceDays.add(weekday);
                              } else {
                                recurrenceDays.remove(weekday);
                              }
                            }),
                          );
                        }),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () async {
                        final title = titleController.text.trim();
                        if (title.isEmpty) return;
                        if (recurrence == TaskRecurrence.weekly && recurrenceDays.isEmpty) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(content: Text('Pick at least one day for a weekly task.')),
                          );
                          return;
                        }

                        final startTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                        final provider = ctx.read<TaskProvider>();
                        if (existing == null) {
                          await provider.addTask(
                            TaskModel(
                              title: title,
                              description: descriptionController.text.trim(),
                              category: category,
                              priority: priority,
                              startTime: startTime,
                              durationMinutes: duration,
                              recurrence: recurrence,
                              recurrenceDays: recurrenceDays,
                              createdAt: DateTime.now(),
                            ),
                          );
                        } else {
                          await provider.updateTask(
                            existing.copyWith(
                              title: title,
                              description: descriptionController.text.trim(),
                              category: category,
                              priority: priority,
                              startTime: startTime,
                              durationMinutes: duration,
                              recurrence: recurrence,
                              recurrenceDays: recurrenceDays,
                            ),
                          );
                        }
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, TaskModel task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${task.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && task.id != null && context.mounted) {
      await context.read<TaskProvider>().deleteTask(task.id!);
    }
  }

  String _scheduleLabel(TaskModel t) {
    final time = Formatters.time(t.startTime);
    switch (t.recurrence) {
      case TaskRecurrence.none:
        return '${Formatters.dayMonthYear(t.startTime)} · $time';
      case TaskRecurrence.daily:
        return 'Every day · $time';
      case TaskRecurrence.weekly:
        final days = t.recurrenceDays.toList()..sort();
        final labels = days.map((d) => _weekdayLabels[d - 1]).join(', ');
        return '$labels · $time';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>().tasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => _openEditor(context)),
        ],
      ),
      body: SafeArea(
        child: tasks.isEmpty
            ? const EmptyState(
                icon: Icons.checklist_outlined,
                title: 'No tasks yet',
                subtitle: 'Tap + to add your first task',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: tasks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final t = tasks[i];
                  return Card(
                    child: ListTile(
                      onTap: () => _openEditor(context, existing: t),
                      leading: CircleAvatar(
                        backgroundColor: t.priority.color.withValues(alpha: 0.15),
                        child: Icon(Icons.flag_outlined, color: t.priority.color, size: 20),
                      ),
                      title: Text(
                        t.title,
                        style: t.isDone
                            ? const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey)
                            : null,
                      ),
                      subtitle: Text('${t.category} · ${_scheduleLabel(t)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: t.isDone,
                            onChanged: (_) => context.read<TaskProvider>().toggleDone(t),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () => _confirmDelete(context, t),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
