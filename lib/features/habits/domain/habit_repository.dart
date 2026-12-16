// Habit-specific repository contract over shared commitment and completion data.

import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/recurrence.dart';
import 'habit_item.dart';
import 'habit_query.dart';

/// Reads and updates recurring habit commitments.
abstract interface class HabitRepository {
  /// Watches active habits matching [query].
  Stream<List<HabitItem>> watchHabits(HabitQuery query);

  /// Loads an active habit and its completion history.
  Future<HabitItem?> getById(String id);

  /// Creates a recurring habit.
  Future<Commitment> create({
    required String title,
    String? notes,
    required CalendarDate startDate,
    required Recurrence recurrence,
    int targetCount = 1,
    Priority priority = Priority.none,
    String? categoryId,
  });

  /// Updates an existing habit without changing completion history.
  Future<Commitment> update(Commitment habit);

  /// Archives a habit.
  Future<void> archive(String id);

  /// Deletes a habit and cascades its completion history.
  Future<void> delete(String id);

  /// Sets the recorded repetition count for a habit and date; zero removes it.
  Future<void> recordCompletion({
    required String habitId,
    required CalendarDate date,
    required int count,
  });

  /// Removes the completion on [date].
  Future<void> removeCompletion(String habitId, CalendarDate date);
}
