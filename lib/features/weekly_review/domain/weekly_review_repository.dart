// Repository contract for persisted weekly reflections and next-week priorities.

import '../../../core/domain/calendar_date.dart';
import 'weekly_review.dart';

/// Reads and updates weekly review notes and priorities.
abstract interface class WeeklyReviewRepository {
  /// Watches a week's saved reflection.
  Stream<WeeklyReview?> watchReview(CalendarDate weekStart);

  /// Watches ordered priorities attached to the week.
  Stream<List<WeeklyPriority>> watchPriorities(CalendarDate weekStart);

  /// Saves reflection text, creating the weekly record when needed.
  Future<WeeklyReview> saveReflection(
    CalendarDate weekStart,
    String wins,
    String improvements,
  );

  /// Adds a nonempty priority.
  Future<WeeklyPriority> addPriority(CalendarDate weekStart, String title);

  /// Edits priority text.
  Future<void> updatePriority(String id, String title);

  /// Changes its completion state.
  Future<void> setPriorityCompleted(String id, bool completed);

  /// Deletes a priority and compacts the list order.
  Future<void> deletePriority(String id);

  /// Reorders all priorities for the review.
  Future<void> reorderPriorities(CalendarDate weekStart, List<String> ids);
}
