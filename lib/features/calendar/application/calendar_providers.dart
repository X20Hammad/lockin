// River-pured providers for smart calendar navigation and agenda data.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/calendar_date.dart';
import '../../../core/providers/today_provider.dart';
import '../../habits/application/habits_providers.dart';
import '../../habits/domain/habit_item.dart';
import '../../stats/domain/stats_calculator.dart';
import '../../today/application/today_providers.dart';
import '../../tasks/domain/task_item.dart';

final calendarSelectedDateProvider =
    NotifierProvider<CalendarSelectedDateNotifier, CalendarDate>(
      CalendarSelectedDateNotifier.new,
    );

class CalendarSelectedDateNotifier extends Notifier<CalendarDate> {
  @override
  CalendarDate build() => ref.watch(todayProvider);

  void select(CalendarDate date) => state = date;

  void previousMonth() {
    final date = state;
    final month = date.month == 1 ? 12 : date.month - 1;
    final year = date.month == 1 ? date.year - 1 : date.year;
    final lastDay = DateTime.utc(year, month + 1, 0).day;
    state = CalendarDate(year, month, date.day > lastDay ? lastDay : date.day);
  }

  void nextMonth() {
    final date = state;
    final month = date.month == 12 ? 1 : date.month + 1;
    final year = date.month == 12 ? date.year + 1 : date.year;
    final lastDay = DateTime.utc(year, month + 1, 0).day;
    state = CalendarDate(year, month, date.day > lastDay ? lastDay : date.day);
  }
}

final calendarViewProvider =
    NotifierProvider<CalendarViewNotifier, CalendarView>(
      CalendarViewNotifier.new,
    );

enum CalendarView { month, week, day }

class CalendarViewNotifier extends Notifier<CalendarView> {
  @override
  CalendarView build() => CalendarView.month;

  void select(CalendarView view) => state = view;
}

final calendarTasksProvider = Provider<AsyncValue<List<TaskItem>>>(
  (ref) => ref.watch(allActiveTaskItemsProvider),
);

final calendarHabitsProvider = Provider<AsyncValue<List<HabitItem>>>(
  (ref) => ref.watch(activeHabitsProvider),
);

bool habitDueOnDate(HabitItem habit, CalendarDate date) =>
    isHabitScheduledOn(habit.commitment, date);
