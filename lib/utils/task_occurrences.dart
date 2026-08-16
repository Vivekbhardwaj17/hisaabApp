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

class PositionedOccurrence {
  final TaskOccurrence occurrence;
  final int column;
  final int totalColumns;

  const PositionedOccurrence({required this.occurrence, required this.column, required this.totalColumns});
}

/// Assigns each occurrence a column (and the total column count of whatever
/// cluster of mutually-overlapping occurrences it belongs to), so a caller
/// can lay overlapping tasks out side-by-side instead of stacking them.
/// Occurrences that don't overlap anything else always get column 0 of 1.
List<PositionedOccurrence> layoutOccurrences(List<TaskOccurrence> occurrences) {
  final sorted = [...occurrences]..sort((a, b) => a.start.compareTo(b.start));
  final result = <PositionedOccurrence>[];
  if (sorted.isEmpty) return result;

  void layoutCluster(List<TaskOccurrence> cluster) {
    final columnEndTimes = <DateTime>[];
    final columnOf = <TaskOccurrence, int>{};
    for (final occ in cluster) {
      var placed = false;
      for (var col = 0; col < columnEndTimes.length; col++) {
        if (!occ.start.isBefore(columnEndTimes[col])) {
          columnEndTimes[col] = occ.end;
          columnOf[occ] = col;
          placed = true;
          break;
        }
      }
      if (!placed) {
        columnOf[occ] = columnEndTimes.length;
        columnEndTimes.add(occ.end);
      }
    }
    final totalColumns = columnEndTimes.length;
    for (final occ in cluster) {
      result.add(PositionedOccurrence(occurrence: occ, column: columnOf[occ]!, totalColumns: totalColumns));
    }
  }

  var cluster = <TaskOccurrence>[sorted.first];
  var clusterEnd = sorted.first.end;
  for (var i = 1; i < sorted.length; i++) {
    final occ = sorted[i];
    if (occ.start.isBefore(clusterEnd)) {
      cluster.add(occ);
      if (occ.end.isAfter(clusterEnd)) clusterEnd = occ.end;
    } else {
      layoutCluster(cluster);
      cluster = [occ];
      clusterEnd = occ.end;
    }
  }
  layoutCluster(cluster);

  return result;
}
