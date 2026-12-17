// Derived daily and weekly totals for the weekly review screen.

import '../../../core/domain/calendar_date.dart';

/// One day's completed work and focus time.
final class WeeklyDayStats {
  /// Creates daily totals.
  const WeeklyDayStats({
    required this.date,
    required this.tasks,
    required this.habits,
    required this.focusSeconds,
  });

  /// Calendar date.
  final CalendarDate date;

  /// Task completions.
  final int tasks;

  /// Fully completed habit days.
  final int habits;

  /// Seconds in completed focus sessions.
  final int focusSeconds;
}

/// Actual stored-record totals for a review week.
final class WeeklyReviewStats {
  /// Creates weekly totals.
  const WeeklyReviewStats({
    required this.tasksCompleted,
    required this.habitCompletions,
    required this.totalFocusSeconds,
    required this.completedFocusSessions,
    required this.bestDay,
    required this.days,
  });

  /// Tasks completed during the review week.
  final int tasksCompleted;

  /// Fully completed habit days in the week.
  final int habitCompletions;

  /// Total time in completed focus sessions.
  final int totalFocusSeconds;

  /// Count of completed focus sessions.
  final int completedFocusSessions;

  /// Date with the most task and habit activity, if any.
  final CalendarDate? bestDay;

  /// Monday through Sunday daily breakdown.
  final List<WeeklyDayStats> days;
}
