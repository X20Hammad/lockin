// Pure streak, completion, weekly consistency, and grace-day calculations.

import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/completion.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/recurrence.dart';

/// Calculated habit consistency statistics.
final class HabitStreak {
  /// Creates streak metrics.
  const HabitStreak({
    required this.current,
    required this.longest,
    required this.totalCompletedDays,
    required this.completionPercent,
    required this.weeklyConsistency,
    this.graceDate,
  });

  /// Current streak of scheduled days or successful weeks.
  final int current;

  /// Longest streak of scheduled days or successful weeks.
  final int longest;

  /// Fully completed scheduled days.
  final int totalCompletedDays;

  /// Percentage of scheduled opportunities completed, without grace credits.
  final double completionPercent;

  /// Percentage of elapsed weeks meeting the weekly goal.
  final double weeklyConsistency;

  /// The single missed day currently being forgiven, if any.
  final CalendarDate? graceDate;
}

/// Calculates habit consistency without writing synthetic completion records.
HabitStreak calculateHabitStreak({
  required Commitment habit,
  required List<Completion> completions,
  required CalendarDate today,
}) {
  final schedule = habit.recurrence;
  final finish = habit.endDate != null && habit.endDate! < today
      ? habit.endDate!
      : today;
  if (habit.status != CommitmentStatus.active || finish < habit.startDate) {
    return const HabitStreak(
      current: 0,
      longest: 0,
      totalCompletedDays: 0,
      completionPercent: 0,
      weeklyConsistency: 0,
    );
  }
  final days = <CalendarDate>[];
  for (var date = habit.startDate; date <= finish; date = date.addDays(1)) {
    if (_eligible(schedule, habit.startDate, date)) days.add(date);
  }
  final done = <CalendarDate>{
    for (final c in completions.where(
      (c) =>
          c.status == CompletionStatus.done &&
          c.count >= habit.targetCount &&
          c.date >= habit.startDate &&
          c.date <= finish,
    ))
      c.date,
  };
  final totalCompleted = done.length;
  if (schedule.type == RecurrenceType.timesPerWeek) {
    return _weekly(habit, days, done, today, totalCompleted);
  }
  final status = <CalendarDate, bool>{
    for (final date in days) date: done.contains(date),
  };
  final longest = _longestWithGrace(days, status);
  final currentResult = _currentWithGrace(days, status, today);
  return HabitStreak(
    current: currentResult.$1,
    longest: longest,
    totalCompletedDays: totalCompleted,
    completionPercent: days.isEmpty ? 0 : totalCompleted * 100 / days.length,
    weeklyConsistency: _weeklyConsistency(days, done),
    graceDate: currentResult.$2,
  );
}

bool _eligible(Recurrence recurrence, CalendarDate start, CalendarDate date) =>
    switch (recurrence.type) {
      RecurrenceType.none => false,
      RecurrenceType.daily || RecurrenceType.timesPerWeek => true,
      RecurrenceType.weekdays => recurrence.daysOfWeek.contains(date.weekday),
      RecurrenceType.everyNDays =>
        start.daysBetween(date) % recurrence.intervalDays! == 0,
    };

(int, CalendarDate?) _currentWithGrace(
  List<CalendarDate> days,
  Map<CalendarDate, bool> done,
  CalendarDate today,
) {
  var current = 0;
  CalendarDate? used;
  final byWeek = <String, bool>{};
  for (final date in days.reversed) {
    final complete = done[date] == true;
    if (complete) {
      current++;
      continue;
    }
    if (byWeek[_weekKey(date)] != true) {
      used = date;
      byWeek[_weekKey(date)] = true;
      current++;
      continue;
    }
    break;
  }
  return (current, used);
}

int _longestWithGrace(List<CalendarDate> days, Map<CalendarDate, bool> done) {
  var best = 0;
  var run = 0;
  final weekUsed = <String>{};
  for (final date in days) {
    if (done[date] == true) {
      run++;
      continue;
    }
    final key = _weekKey(date);
    if (!weekUsed.contains(key)) {
      weekUsed.add(key);
      run++;
    } else {
      best = run > best ? run : best;
      run = 0;
    }
  }
  return run > best ? run : best;
}

HabitStreak _weekly(
  Commitment habit,
  List<CalendarDate> days,
  Set<CalendarDate> done,
  CalendarDate today,
  int totalCompleted,
) {
  final weeks = <String, Set<CalendarDate>>{};
  for (final date in days) {
    weeks.putIfAbsent(_weekKey(date), () => <CalendarDate>{});
    if (done.contains(date)) weeks[_weekKey(date)]!.add(date);
  }
  final required = habit.recurrence.timesPerWeek!;
  final keys = weeks.keys.toList()..sort();
  final successful = <String, bool>{
    for (final key in keys) key: weeks[key]!.length >= required,
  };
  var longest = 0;
  var run = 0;
  for (final key in keys) {
    if (successful[key] == true) {
      run++;
    } else {
      longest = run > longest ? run : longest;
      run = 0;
    }
  }
  longest = run > longest ? run : longest;
  run = 0;
  for (final key in keys.reversed) {
    if (successful[key] == true) {
      run++;
    } else {
      break;
    }
  }
  final totalRequired = required * keys.length;
  final completionPercent = totalRequired == 0
      ? 0.0
      : (totalCompleted * 100 / totalRequired).clamp(0, 100).toDouble();
  final consistency = keys.isEmpty
      ? 0.0
      : successful.values.where((value) => value).length * 100 / keys.length;
  return HabitStreak(
    current: run,
    longest: longest,
    totalCompletedDays: totalCompleted,
    completionPercent: completionPercent,
    weeklyConsistency: consistency,
  );
}

double _weeklyConsistency(List<CalendarDate> days, Set<CalendarDate> done) {
  if (days.isEmpty) return 0;
  final weeks = days.map(_weekKey).toSet();
  final successful = days
      .map(_weekKey)
      .toSet()
      .where(
        (week) => days
            .where((day) => _weekKey(day) == week)
            .every((day) => done.contains(day)),
      )
      .length;
  return successful * 100 / weeks.length;
}

String _weekKey(CalendarDate date) {
  final monday = date.addDays(1 - date.weekday);
  return monday.format();
}
