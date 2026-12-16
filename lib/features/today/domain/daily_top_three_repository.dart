// Repository contract for persisting date-specific Top 3 task selections.

import '../../../core/domain/calendar_date.dart';
import 'daily_top_three_item.dart';

/// Reads and updates the current day's ordered task priorities.
abstract interface class DailyTopThreeRepository {
  /// Watches active task selections for [date].
  Stream<List<DailyTopThreeItem>> watchForDate(CalendarDate date);

  /// Loads active task selections for [date].
  Future<List<DailyTopThreeItem>> getForDate(CalendarDate date);

  /// Adds an active task if fewer than three are selected.
  Future<void> addTask(CalendarDate date, String taskId);

  /// Removes a selected task without deleting the task itself.
  Future<void> removeTask(CalendarDate date, String taskId);

  /// Replaces order with the same selected tasks in [taskIds].
  Future<void> reorder(CalendarDate date, List<String> taskIds);
}
