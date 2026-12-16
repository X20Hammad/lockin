// Habit view model combining a commitment, category, and completion history.

import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/category.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/completion.dart';

/// Habit and its related category and dated completions.
final class HabitItem {
  /// Creates a habit item.
  const HabitItem({
    required this.commitment,
    this.category,
    this.completions = const [],
  });

  /// Shared habit commitment.
  final Commitment commitment;

  /// Optional category.
  final Category? category;

  /// Dated completion history.
  final List<Completion> completions;

  /// Returns the completion record on [date], if present.
  Completion? completionOn(CalendarDate date) {
    for (final completion in completions) {
      if (completion.date == date) return completion;
    }
    return null;
  }

  /// Repetition count recorded on [date].
  int countOn(CalendarDate date) => completionOn(date)?.count ?? 0;

  /// Whether the daily target is complete on [date].
  bool isCompletedOn(CalendarDate date) =>
      countOn(date) >= commitment.targetCount;
}
