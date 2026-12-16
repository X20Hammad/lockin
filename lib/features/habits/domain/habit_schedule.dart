// Pure schedule helpers for habit due-date calculations and labels.

import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/recurrence.dart';

/// Schedule logic for supported recurrence types.
abstract final class HabitSchedule {
  /// Whether [habit] is scheduled on [date].
  static bool isDue(Commitment habit, CalendarDate date) => habit.isDueOn(date);

  /// Formats recurrence into concise user-facing schedule text.
  static String label(Recurrence recurrence) => switch (recurrence.type.name) {
    'daily' => 'Every day',
    'weekdays' => recurrence.daysOfWeek.map(_weekday).join(', '),
    'timesPerWeek' => '${recurrence.timesPerWeek} times per week',
    'everyNDays' => 'Every ${recurrence.intervalDays} days',
    _ => 'Choose a schedule',
  };

  static String _weekday(int day) =>
      const ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day];
}
