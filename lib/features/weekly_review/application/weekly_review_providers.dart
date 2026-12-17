// Reactive weekly review repository, week selection, notes, priorities, and stats.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/completion.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/repositories/commitment_repository.dart';
import '../../../core/domain/repositories/completion_repository.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/providers/today_provider.dart';
import '../../focus/application/focus_controller.dart';
import '../../focus/domain/focus_session.dart';
import '../data/drift_weekly_review_repository.dart';
import '../domain/weekly_review.dart';
import '../domain/weekly_review_repository.dart';
import '../domain/weekly_review_stats.dart';

/// Persisted weekly reflection and priority repository.
final weeklyReviewRepositoryProvider = Provider<WeeklyReviewRepository>(
  (ref) => DriftWeeklyReviewRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

/// Selected Monday-start week.
final selectedReviewWeekProvider =
    NotifierProvider<SelectedReviewWeekNotifier, CalendarDate>(
      SelectedReviewWeekNotifier.new,
    );

/// Owns review week navigation and blocks future weeks.
class SelectedReviewWeekNotifier extends Notifier<CalendarDate> {
  @override
  CalendarDate build() {
    final today = ref.watch(todayProvider);
    return today.addDays(1 - today.weekday);
  }

  /// Moves one week backward.
  void previous() => state = state.addDays(-7);

  /// Moves one week forward, stopping at the current week.
  void next() {
    final today = ref.read(todayProvider);
    final currentMonday = today.addDays(1 - today.weekday);
    if (state < currentMonday) state = state.addDays(7);
  }

  /// Returns to the current week.
  void current() {
    final today = ref.read(todayProvider);
    state = today.addDays(1 - today.weekday);
  }
}

/// Weekly reflection stream.
final weeklyReviewProvider = StreamProvider.family<WeeklyReview?, CalendarDate>(
  (ref, weekStart) =>
      ref.watch(weeklyReviewRepositoryProvider).watchReview(weekStart),
);

/// Ordered priorities stream for a review week.
final weeklyPrioritiesProvider =
    StreamProvider.family<List<WeeklyPriority>, CalendarDate>(
      (ref, weekStart) =>
          ref.watch(weeklyReviewRepositoryProvider).watchPriorities(weekStart),
    );

/// Completion records for a Monday through Sunday week.
final weeklyCompletionsProvider =
    StreamProvider.family<
      List<Completion>,
      ({CalendarDate from, CalendarDate to})
    >(
      (ref, range) => ref
          .watch(completionRepositoryProvider)
          .watchInRange(range.from, range.to),
    );

/// Commitments used to distinguish task completion from habit completion.
final weeklyCommitmentsProvider = StreamProvider<List<Commitment>>(
  (ref) => ref
      .watch(commitmentRepositoryProvider)
      .watchAll(const CommitmentFilter(status: null, newestFirst: false)),
);

/// Completed focus sessions for the selected week.
final weeklyFocusSessionsProvider =
    StreamProvider.family<
      List<FocusSession>,
      ({CalendarDate from, CalendarDate to})
    >(
      (ref, range) => ref
          .watch(focusRepositoryProvider)
          .watchCompletedInRange(range.from, range.to),
    );

/// Weekly totals derived from current completion and focus records.
final weeklyReviewStatsProvider = Provider<AsyncValue<WeeklyReviewStats>>((
  ref,
) {
  final monday = ref.watch(selectedReviewWeekProvider);
  final sunday = monday.addDays(6);
  final range = (from: monday, to: sunday);
  final completionValue = ref.watch(weeklyCompletionsProvider(range));
  final focusValue = ref.watch(weeklyFocusSessionsProvider(range));
  final commitmentValue = ref.watch(weeklyCommitmentsProvider);
  if (completionValue.hasError)
    return AsyncValue.error(
      completionValue.error!,
      completionValue.stackTrace!,
    );
  if (focusValue.hasError)
    return AsyncValue.error(focusValue.error!, focusValue.stackTrace!);
  if (commitmentValue.hasError)
    return AsyncValue.error(
      commitmentValue.error!,
      commitmentValue.stackTrace!,
    );
  if (!completionValue.hasValue ||
      !focusValue.hasValue ||
      !commitmentValue.hasValue)
    return const AsyncValue.loading();
  final commitments = {
    for (final item in commitmentValue.value!) item.id: item,
  };
  final tasksByDay = <CalendarDate, int>{};
  final habitsByDay = <CalendarDate, int>{};
  for (final record in completionValue.value!.where(
    (item) => item.status == CompletionStatus.done,
  )) {
    final commitment = commitments[record.commitmentId];
    if (commitment == null) continue;
    if (commitment.type == CommitmentType.task) {
      tasksByDay.update(record.date, (count) => count + 1, ifAbsent: () => 1);
    } else if (record.count >= commitment.targetCount &&
        _scheduled(commitment, record.date)) {
      habitsByDay.update(record.date, (count) => count + 1, ifAbsent: () => 1);
    }
  }
  final focusByDay = <CalendarDate, int>{};
  final focusSessionsByDay = <CalendarDate, int>{};
  for (final session in focusValue.value!) {
    final ended = session.completedAt;
    if (ended == null) continue;
    final date = CalendarDate.fromDateTime(ended.toLocal());
    focusByDay.update(
      date,
      (seconds) => seconds + session.elapsedSeconds,
      ifAbsent: () => session.elapsedSeconds,
    );
    focusSessionsByDay.update(date, (count) => count + 1, ifAbsent: () => 1);
  }
  final days = <WeeklyDayStats>[];
  for (var date = monday; date <= sunday; date = date.addDays(1)) {
    days.add(
      WeeklyDayStats(
        date: date,
        tasks: tasksByDay[date] ?? 0,
        habits: habitsByDay[date] ?? 0,
        focusSeconds: focusByDay[date] ?? 0,
      ),
    );
  }
  final bestDay =
      days.isEmpty ||
          days.every(
            (day) =>
                day.tasks + day.habits + (focusSessionsByDay[day.date] ?? 0) ==
                0,
          )
      ? null
      : days
            .reduce(
              (a, b) =>
                  a.tasks + a.habits + (focusSessionsByDay[a.date] ?? 0) >=
                      b.tasks + b.habits + (focusSessionsByDay[b.date] ?? 0)
                  ? a
                  : b,
            )
            .date;
  final focusSessions = focusValue.value!;
  return AsyncValue.data(
    WeeklyReviewStats(
      tasksCompleted: tasksByDay.values.fold(0, (sum, count) => sum + count),
      habitCompletions: habitsByDay.values.fold(0, (sum, count) => sum + count),
      totalFocusSeconds: focusSessions.fold(
        0,
        (sum, session) => sum + session.elapsedSeconds,
      ),
      completedFocusSessions: focusSessions.length,
      bestDay: bestDay,
      days: List.unmodifiable(days),
    ),
  );
});

bool _scheduled(Commitment habit, CalendarDate date) {
  if (date < habit.startDate ||
      (habit.endDate != null && date > habit.endDate!))
    return false;
  return switch (habit.recurrence.type) {
    RecurrenceType.none => false,
    RecurrenceType.daily || RecurrenceType.timesPerWeek => true,
    RecurrenceType.weekdays => habit.recurrence.daysOfWeek.contains(
      date.weekday,
    ),
    RecurrenceType.everyNDays =>
      habit.startDate.daysBetween(date) % habit.recurrence.intervalDays! == 0,
  };
}
