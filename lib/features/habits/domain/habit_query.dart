// Immutable query options for active habit lists.

import '../../../core/domain/calendar_date.dart';

/// Habit list completion filter.
enum HabitFilter { all, dueToday, completedToday }

/// Query options for habit lists.
final class HabitQuery {
  /// Creates a habit query.
  const HabitQuery({this.filter = HabitFilter.all, required this.today});

  /// Current filter.
  final HabitFilter filter;

  /// Date used for schedule and completion filters.
  final CalendarDate today;
}
