// Pure grouping of open due-date-sorted tasks into display sections.

import '../../../core/domain/calendar_date.dart';
import 'task_item.dart';

/// Task groups rendered by the due-date list.
final class TaskGroups {
  /// Creates grouped task sections.
  const TaskGroups({
    this.overdue = const [],
    this.today = const [],
    this.upcoming = const [],
    this.noDueDate = const [],
  });

  /// Past-due tasks.
  final List<TaskItem> overdue;

  /// Tasks due today.
  final List<TaskItem> today;

  /// Tasks due in the future.
  final List<TaskItem> upcoming;

  /// Tasks without a due date.
  final List<TaskItem> noDueDate;

  /// Visible sections in product order.
  Map<String, List<TaskItem>> get nonEmpty => {
    if (overdue.isNotEmpty) 'Overdue': overdue,
    if (today.isNotEmpty) 'Today': today,
    if (upcoming.isNotEmpty) 'Upcoming': upcoming,
    if (noDueDate.isNotEmpty) 'No due date': noDueDate,
  };
}

/// Groups task items relative to [today], omitting completed tasks.
TaskGroups groupTasks(List<TaskItem> tasks, CalendarDate today) {
  final overdue = <TaskItem>[];
  final dueToday = <TaskItem>[];
  final upcoming = <TaskItem>[];
  final noDate = <TaskItem>[];
  for (final task in tasks.where((item) => !item.isCompleted)) {
    final due = task.commitment.dueDate;
    if (due == null) {
      noDate.add(task);
    } else if (due < today) {
      overdue.add(task);
    } else if (due == today) {
      dueToday.add(task);
    } else {
      upcoming.add(task);
    }
  }
  return TaskGroups(
    overdue: overdue,
    today: dueToday,
    upcoming: upcoming,
    noDueDate: noDate,
  );
}
