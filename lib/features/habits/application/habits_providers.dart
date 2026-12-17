// Riverpod providers for active habits, due filters, details, and streaks.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/calendar_date.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/providers/today_provider.dart';
import '../../reminders/application/reminder_providers.dart';
import '../../gamification/data/gamification_service.dart';
import '../data/drift_habit_repository.dart';
import '../domain/habit_item.dart';
import '../domain/habit_query.dart';
import '../domain/habit_repository.dart';
import '../domain/habit_streak.dart';

/// Habit repository using shared commitments and completions.
final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => DriftHabitRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
    ref.watch(completionRepositoryProvider),
    reminders: ref.watch(reminderRepositoryProvider),
    gamification: ref.watch(gamificationServiceProvider),
  ),
);

/// Selected Habits tab filter.
final habitFilterProvider = NotifierProvider<HabitFilterNotifier, HabitFilter>(
  HabitFilterNotifier.new,
);

/// Owns the active habit list filter.
class HabitFilterNotifier extends Notifier<HabitFilter> {
  @override
  HabitFilter build() => HabitFilter.all;

  /// Changes the list filter.
  void setFilter(HabitFilter filter) => state = filter;
}

/// Active habits matching the selected list filter.
final habitsProvider = StreamProvider<List<HabitItem>>(
  (ref) => ref
      .watch(habitRepositoryProvider)
      .watchHabits(
        HabitQuery(
          filter: ref.watch(habitFilterProvider),
          today: ref.watch(todayProvider),
        ),
      ),
);

/// All active habits, regardless of the selected UI filter.
final activeHabitsProvider = StreamProvider<List<HabitItem>>(
  (ref) => ref
      .watch(habitRepositoryProvider)
      .watchHabits(HabitQuery(today: ref.watch(todayProvider))),
);

/// One habit with its recent and full completion history.
final habitDetailsProvider = FutureProvider.family<HabitItem?, String>(
  (ref, id) => ref.watch(habitRepositoryProvider).getById(id),
);

/// Current streak calculation for one habit and date.
final habitStreakProvider =
    Provider.family<HabitStreak, ({String id, CalendarDate today})>((ref, key) {
      final habits =
          ref.watch(activeHabitsProvider).value ?? const <HabitItem>[];
      for (final item in habits) {
        if (item.commitment.id == key.id) {
          return calculateHabitStreak(
            habit: item.commitment,
            completions: item.completions,
            today: ref.watch(todayProvider),
          );
        }
      }
      return const HabitStreak(
        current: 0,
        longest: 0,
        totalCompletedDays: 0,
        completionPercent: 0,
        weeklyConsistency: 0,
      );
    });
