// Pure calculations for range-aware task, habit, and activity statistics.

import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/completion.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/recurrence.dart';
import '../../habits/domain/habit_item.dart';
import '../../habits/domain/habit_streak.dart';
import 'stats_period.dart';
import 'stats_snapshot.dart';

/// Calculates statistics from existing commitment and completion records.
StatsSnapshot calculateStats({
  required List<Commitment> commitments,
  required List<Completion> completions,
  required List<HabitItem> activeHabits,
  required StatsDateRange range,
  required CalendarDate heatmapStart,
  required CalendarDate today,
}) {
  final byId = {for (final item in commitments) item.id: item};
  final activity = <CalendarDate, int>{};
  final taskActivity = <CalendarDate, int>{};
  final habitActivity = <CalendarDate, int>{};
  final taskDoneIds = <String>{};
  final habitDone = <(String, CalendarDate)>{};
  for (final record in completions) {
    if (record.status != CompletionStatus.done || record.date > today) continue;
    final commitment = byId[record.commitmentId];
    if (commitment == null) continue;
    if (commitment.type == CommitmentType.task) {
      if (record.date >= range.from && record.date <= range.to)
        taskDoneIds.add(commitment.id);
      if (record.date < heatmapStart) continue;
      activity.update(record.date, (count) => count + 1, ifAbsent: () => 1);
      taskActivity.update(record.date, (count) => count + 1, ifAbsent: () => 1);
    } else if (record.count >= commitment.targetCount &&
        isHabitScheduledOn(commitment, record.date)) {
      habitDone.add((commitment.id, record.date));
      if (record.date < heatmapStart) continue;
      activity.update(record.date, (count) => count + 1, ifAbsent: () => 1);
      habitActivity.update(
        record.date,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
  }
  final activeTasks = commitments
      .where(
        (item) =>
            item.type == CommitmentType.task &&
            item.status == CommitmentStatus.active,
      )
      .toList();
  final incomplete = activeTasks
      .where(
        (item) =>
            item.dueDate != null &&
            item.dueDate! >= range.from &&
            item.dueDate! <= range.to &&
            !taskDoneIds.contains(item.id),
      )
      .length;
  final scheduled = <(String, CalendarDate)>{};
  final quotaDaysByWeek = <(String, CalendarDate), int>{};
  for (final habit in commitments.where(
    (item) =>
        item.type == CommitmentType.habit &&
        item.status == CommitmentStatus.active,
  )) {
    final start = habit.startDate > range.from ? habit.startDate : range.from;
    final finish = habit.endDate != null && habit.endDate! < range.to
        ? habit.endDate!
        : range.to;
    for (var day = start; day <= finish && day <= today; day = day.addDays(1)) {
      if (!isHabitScheduledOn(habit, day)) continue;
      if (habit.recurrence.type == RecurrenceType.timesPerWeek) {
        final monday = day.addDays(1 - day.weekday);
        quotaDaysByWeek.update(
          (habit.id, monday),
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      } else {
        scheduled.add((habit.id, day));
      }
    }
  }
  final completedHabits = habitDone
      .where((entry) => entry.$2 >= range.from && entry.$2 <= range.to)
      .length;
  final activeHabitIds = commitments
      .where(
        (item) =>
            item.type == CommitmentType.habit &&
            item.status == CommitmentStatus.active,
      )
      .map((item) => item.id)
      .toSet();
  final completedQuotaDaysByWeek = <(String, CalendarDate), int>{};
  var completedActiveHabits = 0;
  for (final entry in habitDone.where(
    (entry) =>
        entry.$2 >= range.from &&
        entry.$2 <= range.to &&
        activeHabitIds.contains(entry.$1),
  )) {
    final habit = byId[entry.$1]!;
    if (habit.recurrence.type == RecurrenceType.timesPerWeek) {
      final monday = entry.$2.addDays(1 - entry.$2.weekday);
      completedQuotaDaysByWeek.update(
        (habit.id, monday),
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    } else {
      completedActiveHabits++;
    }
  }
  for (final entry in completedQuotaDaysByWeek.entries) {
    final habit = byId[entry.key.$1]!;
    final available = quotaDaysByWeek[entry.key] ?? 0;
    final goal = (habit.recurrence.timesPerWeek ?? 0)
        .clamp(0, available)
        .toInt();
    completedActiveHabits += entry.value.clamp(0, goal).toInt();
  }
  final scheduledInRange =
      scheduled.length +
      quotaDaysByWeek.entries.fold<int>(0, (sum, entry) {
        final habit = byId[entry.key.$1]!;
        return sum +
            (habit.recurrence.timesPerWeek ?? 0).clamp(0, entry.value).toInt();
      });
  final completedTasks = taskDoneIds.length;
  final taskDenominator = completedTasks + incomplete;
  final taskRate = _percent(completedTasks, taskDenominator);
  final habitRate = _percent(completedActiveHabits, scheduledInRange);
  final overallDenominator = taskDenominator + scheduledInRange;
  final overall = _percent(
    completedTasks + completedActiveHabits,
    overallDenominator,
  );
  var latest = today;
  if ((activity[latest] ?? 0) == 0 && (activity[latest.addDays(-1)] ?? 0) > 0)
    latest = latest.addDays(-1);
  var current = 0;
  for (var day = latest; (activity[day] ?? 0) > 0; day = day.addDays(-1)) {
    current++;
  }
  var best = 0;
  var run = 0;
  for (var day = heatmapStart; day <= today; day = day.addDays(1)) {
    if ((activity[day] ?? 0) > 0) {
      run++;
      if (run > best) best = run;
    } else {
      run = 0;
    }
  }
  final trendStart = range.to.addDays(-6) > range.from
      ? range.to.addDays(-6)
      : range.from;
  final trend = <DailyActivity>[];
  for (var day = trendStart; day <= range.to; day = day.addDays(1)) {
    trend.add(
      DailyActivity(
        date: day,
        tasks: taskActivity[day] ?? 0,
        habits: habitActivity[day] ?? 0,
      ),
    );
  }
  final streaks = activeHabits.map(
    (item) => calculateHabitStreak(
      habit: item.commitment,
      completions: item.completions,
      today: today,
    ),
  );
  final currentHabitStreak = streaks.fold<int>(
    0,
    (best, streak) => streak.current > best ? streak.current : best,
  );
  final bestHabitStreak = streaks.fold<int>(
    0,
    (best, streak) => streak.longest > best ? streak.longest : best,
  );
  return StatsSnapshot(
    tasksCompleted: completedTasks,
    tasksIncomplete: incomplete,
    taskRate: taskRate,
    habitsCompleted: completedHabits,
    habitsScheduled: scheduledInRange,
    habitConsistency: habitRate,
    overallRate: overall,
    currentActivityStreak: current,
    bestActivityStreak: best,
    bestHabitCurrentStreak: currentHabitStreak,
    bestHabitStreak: bestHabitStreak,
    activityByDate: Map.unmodifiable(activity),
    dailyTrend: List.unmodifiable(trend),
  );
}

/// Whether a commitment's recurrence schedules it on a calendar day.
bool isHabitScheduledOn(Commitment habit, CalendarDate date) {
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

double _percent(int count, int total) => total == 0 ? 0 : count * 100 / total;
