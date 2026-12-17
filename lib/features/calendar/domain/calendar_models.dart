// Calendar view models used by the smart calendar feature.

import '../../../core/domain/calendar_date.dart';
import '../../tasks/domain/task_item.dart';
import '../../habits/domain/habit_item.dart';

enum SmartCalendarView { month, week, day }

final class CalendarAgendaItem {
  const CalendarAgendaItem({
    required this.date,
    required this.tasks,
    required this.habits,
  });

  final CalendarDate date;
  final List<TaskItem> tasks;
  final List<HabitItem> habits;
}
