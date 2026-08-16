import '../models/task_model.dart';

class TaskOccurrence {
  final TaskModel task;
  final DateTime start;
  final DateTime end;

  const TaskOccurrence({required this.task, required this.start, required this.end});
}

bool _isSameDate(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Expands [tasks] into concrete occurrences that fall on [date], taking each
/// task's recurrence rule into account. A one-off task appears only on its
/// own date; daily/weekly tasks appear on every date they recur on (from
/// their original start date onward), each keeping the task's time-of-day
/// and duration. Results are sorted by start time.
List<TaskOccurrence> occurrencesForDate(List<TaskModel> tasks, DateTime date) {
  final day = _dateOnly(date);
  final results = <TaskOccurrence>[];

  for (final task in tasks) {
    final anchor = _dateOnly(task.startTime);
    if (day.isBefore(anchor)) continue;

    switch (task.recurrence) {
      case TaskRecurrence.none:
        if (_isSameDate(task.startTime, day)) {
          results.add(TaskOccurrence(task: task, start: task.startTime, end: task.endTime));
        }
      case TaskRecurrence.daily:
        final start = DateTime(day.year, day.month, day.day, task.startTime.hour, task.startTime.minute);
        results.add(TaskOccurrence(task: task, start: start, end: start.add(Duration(minutes: task.durationMinutes))));
      case TaskRecurrence.weekly:
        if (task.recurrenceDays.contains(day.weekday)) {
          final start = DateTime(day.year, day.month, day.day, task.startTime.hour, task.startTime.minute);
          results
              .add(TaskOccurrence(task: task, start: start, end: start.add(Duration(minutes: task.durationMinutes))));
        }
    }
  }

  results.sort((a, b) => a.start.compareTo(b.start));
  return results;
}
