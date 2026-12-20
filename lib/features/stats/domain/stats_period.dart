// Statistics date range options and calendar-safe range calculations.

import '../../../core/domain/calendar_date.dart';

/// Available Stats dashboard windows.
enum StatsPeriod { thisWeek, thisMonth, last30Days, thisYear }

/// Inclusive calendar range used by statistics.
final class StatsDateRange {
  /// Creates an inclusive range.
  const StatsDateRange(this.from, this.to);

  /// First included day.
  final CalendarDate from;

  /// Last included day.
  final CalendarDate to;
}

/// Resolves [period] through the current local calendar day.
StatsDateRange statsDateRange(StatsPeriod period, CalendarDate today) {
  final from = switch (period) {
    StatsPeriod.thisWeek => today.addDays(1 - today.weekday),
    StatsPeriod.thisMonth => CalendarDate(today.year, today.month, 1),
    StatsPeriod.last30Days => today.addDays(-29),
    StatsPeriod.thisYear => CalendarDate(today.year, 1, 1),
  };
  return StatsDateRange(from, today);
}
