import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/task_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/task_occurrences.dart';
import '../../widgets/empty_state.dart';

const int _startHour = 5;
const int _endHour = 24;
const double _pxPerMinute = 1.2;
const double _timelineLeftInset = 68;
const double _timelineRightInset = 12;
const double _columnGap = 6;

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<TaskProvider>().load());
  }

  void _changeDay(int delta) {
    setState(() => _date = _date.add(Duration(days: delta)));
  }

  void _showOccurrence(TaskOccurrence occurrence) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        final t = occurrence.task;
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: t.priority.color.withValues(alpha: 0.15),
                    child: Icon(Icons.flag_outlined, color: t.priority.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.title, style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        Text(
                          '${Formatters.time(occurrence.start)} – ${Formatters.time(occurrence.end)} · ${t.category}',
                          style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (t.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(t.description),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.read<TaskProvider>().toggleDone(t);
                        Navigator.of(ctx).pop();
                      },
                      icon: Icon(t.isDone ? Icons.replay : Icons.check),
                      label: Text(t.isDone ? 'Mark Not Done' : 'Mark Done'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        context.push('/tasks');
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit in Tasks'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>().tasks;
    final occurrences = occurrencesForDate(tasks, _date);
    final isToday = DateTime.now().year == _date.year &&
        DateTime.now().month == _date.month &&
        DateTime.now().day == _date.day;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => _changeDay(-1)),
                  Column(
                    children: [
                      Text(
                        isToday ? 'Today' : Formatters.groupLabel(_date),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        Formatters.fullDate(_date),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                  IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => _changeDay(1)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: occurrences.isEmpty
                  ? const EmptyState(
                      icon: Icons.view_timeline_outlined,
                      title: 'Nothing scheduled',
                      subtitle: 'Tasks with a time will show up here',
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final positioned = layoutOccurrences(occurrences);
                        final availableWidth = constraints.maxWidth - _timelineLeftInset - _timelineRightInset;

                        return SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: SizedBox(
                            height: (_endHour - _startHour) * 60 * _pxPerMinute,
                            child: Stack(
                              children: [
                                for (var h = _startHour; h <= _endHour; h++)
                                  Positioned(
                                    top: (h - _startHour) * 60 * _pxPerMinute,
                                    left: 0,
                                    right: 0,
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 56,
                                          child: Padding(
                                            padding: const EdgeInsets.only(left: 12),
                                            child: Text(
                                              _hourLabel(h),
                                              style:
                                                  Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                                            ),
                                          ),
                                        ),
                                        const Expanded(child: Divider(height: 1)),
                                        const SizedBox(width: 12),
                                      ],
                                    ),
                                  ),
                                for (final item in positioned)
                                  Builder(builder: (context) {
                                    final occurrence = item.occurrence;
                                    final colWidth =
                                        (availableWidth - _columnGap * (item.totalColumns - 1)) / item.totalColumns;
                                    final left = _timelineLeftInset + item.column * (colWidth + _columnGap);

                                    return Positioned(
                                      top: _minutesFromStart(occurrence.start) * _pxPerMinute,
                                      left: left,
                                      width: colWidth,
                                      height: (occurrence.end.difference(occurrence.start).inMinutes * _pxPerMinute)
                                          .clamp(46.0, double.infinity),
                                      child: GestureDetector(
                                        onTap: () => _showOccurrence(occurrence),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: occurrence.task.priority.color.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border(
                                              left: BorderSide(color: occurrence.task.priority.color, width: 3),
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                occurrence.task.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  decoration:
                                                      occurrence.task.isDone ? TextDecoration.lineThrough : null,
                                                ),
                                              ),
                                              Text(
                                                '${Formatters.time(occurrence.start)} – ${Formatters.time(occurrence.end)}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(color: Colors.grey),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  double _minutesFromStart(DateTime time) {
    return ((time.hour - _startHour) * 60 + time.minute).toDouble();
  }

  String _hourLabel(int hour) {
    final period = hour < 12 || hour == 24 ? 'AM' : 'PM';
    final display = hour % 12 == 0 ? 12 : hour % 12;
    return '$display $period';
  }
}
