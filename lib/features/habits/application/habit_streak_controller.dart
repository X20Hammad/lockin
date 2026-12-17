// Coordinates habit completion changes through the habit repository.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/calendar_date.dart';
import '../../gamification/data/gamification_service.dart';
import 'habits_providers.dart';

/// Updates the repetition count without creating a separate completion store.
final habitStreakControllerProvider = Provider<HabitStreakController>(
  (ref) => HabitStreakController(ref),
);

/// Controller for a habit's dated repetition progress.
class HabitStreakController {
  /// Creates the controller.
  const HabitStreakController(this.ref);

  /// Provider access for the habit repository.
  final Ref ref;

  /// Sets [count] for a habit on [date], removing the record when zero.
  Future<void> setCount(String habitId, CalendarDate date, int count) async {
    await ref
        .read(habitRepositoryProvider)
        .recordCompletion(habitId: habitId, date: date, count: count);
    ref.invalidate(gamificationSnapshotProvider);
  }
}
