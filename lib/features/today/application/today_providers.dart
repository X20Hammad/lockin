// Reactive providers for daily tasks, habits, and Top 3 task selections.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/calendar_date.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/providers/today_provider.dart';
import '../../habits/application/habits_providers.dart';
import '../../habits/domain/habit_item.dart';
import '../../habits/domain/habit_query.dart';
import '../../tasks/application/tasks_providers.dart';
import '../../tasks/domain/task_item.dart';
import '../../tasks/domain/task_query.dart';
import '../data/drift_daily_top_three_repository.dart';
import '../domain/daily_top_three_item.dart';
import '../domain/daily_top_three_repository.dart';

/// Top 3 repository for local daily selections.
final dailyTopThreeRepositoryProvider = Provider<DailyTopThreeRepository>(
  (ref) => DriftDailyTopThreeRepository(ref.watch(appDatabaseProvider)),
);

/// All active tasks for resolving selections and offering Top 3 choices.
final allActiveTaskItemsProvider = StreamProvider<List<TaskItem>>(
  (ref) => ref
      .watch(taskRepositoryProvider)
      .watchTasks(
        const TaskQuery(
          completionFilter: TaskCompletionFilter.all,
          sort: TaskSort.dueDate,
        ),
      ),
);

/// Active, non-future tasks used on the dashboard and in its Top 3 chooser.
final todayTaskItemsProvider = StreamProvider<List<TaskItem>>((ref) {
  final date = ref.watch(todayProvider);
  return ref
      .watch(taskRepositoryProvider)
      .watchTasks(
        const TaskQuery(
          completionFilter: TaskCompletionFilter.all,
          sort: TaskSort.dueDate,
        ),
      )
      .map(
        (items) => items
            .where(
              (item) =>
                  item.commitment.dueDate != null &&
                  item.commitment.dueDate! <= date,
            )
            .toList(growable: false),
      );
});

/// Tasks with a due date equal to today, including completed tasks.
final tasksDueTodayProvider = Provider<AsyncValue<List<TaskItem>>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(todayTaskItemsProvider)
      .whenData(
        (items) => items
            .where((item) => item.commitment.dueDate == today)
            .toList(growable: false),
      );
});

/// Active habits scheduled for today.
final habitsDueTodayProvider = StreamProvider<List<HabitItem>>(
  (ref) => ref
      .watch(habitRepositoryProvider)
      .watchHabits(
        HabitQuery(
          filter: HabitFilter.dueToday,
          today: ref.watch(todayProvider),
        ),
      ),
);

/// Current date's ordered task priorities.
final dailyTopThreeProvider = StreamProvider<List<DailyTopThreeItem>>((ref) {
  final date = ref.watch(todayProvider);
  return ref.watch(dailyTopThreeRepositoryProvider).watchForDate(date);
});

/// Aggregates progress counts without reading the database from widgets.
final todayProgressProvider = Provider<AsyncValue<TodayProgress>>((ref) {
  final taskValue = ref.watch(tasksDueTodayProvider);
  final habitValue = ref.watch(habitsDueTodayProvider);
  if (taskValue.hasError) {
    return AsyncValue.error(taskValue.error!, taskValue.stackTrace!);
  }
  if (habitValue.hasError) {
    return AsyncValue.error(habitValue.error!, habitValue.stackTrace!);
  }
  if (!taskValue.hasValue || !habitValue.hasValue) {
    return const AsyncValue.loading();
  }
  final tasks = taskValue.value!;
  final habits = habitValue.value!;
  final taskDone = tasks.where((item) => item.isCompleted).length;
  final habitDone = habits
      .where((item) => item.isCompletedOn(ref.watch(todayProvider)))
      .length;
  final total = tasks.length + habits.length;
  return AsyncValue.data(
    TodayProgress(
      tasksDone: taskDone,
      tasksTotal: tasks.length,
      habitsDone: habitDone,
      habitsTotal: habits.length,
      ratio: total == 0 ? 0 : (taskDone + habitDone) / total,
    ),
  );
});

/// Daily task and habit progress summary.
final class TodayProgress {
  /// Creates progress counts.
  const TodayProgress({
    required this.tasksDone,
    required this.tasksTotal,
    required this.habitsDone,
    required this.habitsTotal,
    required this.ratio,
  });

  /// Completed due-today tasks.
  final int tasksDone;

  /// Total due-today tasks.
  final int tasksTotal;

  /// Fully completed due-today habits.
  final int habitsDone;

  /// Total habits scheduled today.
  final int habitsTotal;

  /// Overall fraction from 0 to 1.
  final double ratio;
}

/// Preserves date dependency typing in dashboard surfaces.
final todayDateProvider = Provider<CalendarDate>(
  (ref) => ref.watch(todayProvider),
);
