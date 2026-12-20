// Statistics values derived from commitments and dated completion records.

import '../../../core/domain/calendar_date.dart';

/// Task and completed habit activity for one day.
final class DailyActivity {
  /// Creates daily activity.
  const DailyActivity({
    required this.date,
    required this.tasks,
    required this.habits,
  });

  /// Calendar date.
  final CalendarDate date;

  /// Task completion records.
  final int tasks;

  /// Fully completed, scheduled habit days.
  final int habits;
}

/// Dashboard data after applying the selected date range.
final class StatsSnapshot {
  /// Creates a statistics snapshot.
  const StatsSnapshot({
    required this.tasksCompleted,
    required this.tasksIncomplete,
    required this.taskRate,
    required this.habitsCompleted,
    required this.habitsScheduled,
    required this.habitConsistency,
    required this.overallRate,
    required this.currentActivityStreak,
    required this.bestActivityStreak,
    required this.bestHabitCurrentStreak,
    required this.bestHabitStreak,
    required this.activityByDate,
    required this.dailyTrend,
  });

  /// Tasks completed in the range.
  final int tasksCompleted;

  /// Active tasks due within the selected range without a completion record in that range.
  final int tasksIncomplete;

  /// Task completion percentage.
  final double taskRate;

  /// Fully completed habit days in the range.
  final int habitsCompleted;

  /// Scheduled habit days in the range through today.
  final int habitsScheduled;

  /// Habit consistency percentage.
  final double habitConsistency;

  /// Overall completion percentage across eligible task and habit items.
  final double overallRate;

  /// Current daily activity streak in the loaded 365-day activity window.
  final int currentActivityStreak;

  /// Best activity streak in the loaded 365-day window.
  final int bestActivityStreak;

  /// Highest current streak among active habits.
  final int bestHabitCurrentStreak;

  /// Highest historical streak among active habits.
  final int bestHabitStreak;

  /// Real activity counts for heatmap days.
  final Map<CalendarDate, int> activityByDate;

  /// Daily trend values for the selected range's most recent seven days.
  final List<DailyActivity> dailyTrend;
}
