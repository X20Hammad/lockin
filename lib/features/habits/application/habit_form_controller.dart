// Validates and persists habit creation and editing.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/domain/recurrence.dart';
import 'habits_providers.dart';

/// Habit creation and update operations.
final habitFormControllerProvider = Provider<HabitFormController>(
  (ref) => HabitFormController(ref),
);

/// Validates form values before delegating to the repository.
class HabitFormController {
  /// Creates a form controller.
  const HabitFormController(this.ref);

  /// Provider access.
  final Ref ref;

  /// Creates a recurring habit after validating all required values.
  Future<Commitment> create({
    required String title,
    String? notes,
    required CalendarDate startDate,
    required Recurrence recurrence,
    required int targetCount,
    required Priority priority,
    String? categoryId,
  }) {
    if (recurrence.type == RecurrenceType.none) {
      throw const ValidationException('Choose a recurring schedule.');
    }
    if (recurrence.type == RecurrenceType.timesPerWeek &&
        (recurrence.timesPerWeek == null ||
            recurrence.timesPerWeek! < 1 ||
            recurrence.timesPerWeek! > 7)) {
      throw const ValidationException(
        'Weekly frequency must be between 1 and 7.',
      );
    }
    if (recurrence.type == RecurrenceType.everyNDays &&
        (recurrence.intervalDays == null || recurrence.intervalDays! < 2)) {
      throw const ValidationException('Interval must be at least 2 days.');
    }
    return ref
        .read(habitRepositoryProvider)
        .create(
          title: title,
          notes: notes,
          startDate: startDate,
          recurrence: recurrence,
          targetCount: targetCount,
          priority: priority,
          categoryId: categoryId,
        );
  }

  /// Updates an existing recurring habit.
  Future<Commitment> update(Commitment habit) =>
      ref.read(habitRepositoryProvider).update(habit);
}
