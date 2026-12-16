// Domain entity for one ordered daily Top 3 task selection.

import '../../../core/domain/calendar_date.dart';

/// A selected task and its ordered slot for one calendar date.
final class DailyTopThreeItem {
  /// Creates a Top 3 selection.
  const DailyTopThreeItem({
    required this.id,
    required this.date,
    required this.commitmentId,
    required this.position,
  });

  /// UUID for this selection.
  final String id;

  /// Local date for this selection.
  final CalendarDate date;

  /// Selected task commitment ID.
  final String commitmentId;

  /// Slot from 1 through 3.
  final int position;
}
