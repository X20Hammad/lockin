// Focused tests for habit recurrence, completion thresholds, and grace days.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/commitment.dart';
import 'package:lockin/core/domain/completion.dart';
import 'package:lockin/core/domain/enums.dart';
import 'package:lockin/core/domain/recurrence.dart';
import 'package:lockin/features/habits/domain/habit_streak.dart';

void main() {
  final monday = CalendarDate(2026, 12, 7);
  final thursday = CalendarDate(2026, 12, 10);

  Commitment habit({Recurrence? recurrence, int target = 1}) => Commitment(
    id: 'habit',
    type: CommitmentType.habit,
    title: 'Read',
    startDate: monday,
    recurrence: recurrence ?? Recurrence.daily(),
    targetCount: target,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  );

  Completion completion(CalendarDate date, {int count = 1}) => Completion(
    id: date.format(),
    commitmentId: 'habit',
    date: date,
    count: count,
    completedAt: DateTime.utc(2026),
  );

  test('weekday recurrence only includes selected weekdays', () {
    final item = habit(recurrence: Recurrence.onWeekdays({1, 3, 5}));
    expect(item.isDueOn(monday), isTrue);
    expect(item.isDueOn(monday.addDays(1)), isFalse);
    expect(item.isDueOn(monday.addDays(2)), isTrue);
  });

  test('target count gates completed days and percentage', () {
    final result = calculateHabitStreak(
      habit: habit(target: 2),
      completions: [
        completion(monday, count: 1),
        completion(monday.addDays(1), count: 2),
      ],
      today: monday.addDays(1),
    );
    expect(result.totalCompletedDays, 1);
    expect(result.completionPercent, 50);
  });

  test('one missed eligible day is forgiven without a fake completion', () {
    final missed = monday.addDays(2);
    final history = [
      completion(monday),
      completion(monday.addDays(1)),
      completion(monday.addDays(3)),
    ];
    final result = calculateHabitStreak(
      habit: habit(),
      completions: history,
      today: thursday,
    );
    expect(result.current, 4);
    expect(result.graceDate, missed);
    expect(result.totalCompletedDays, 3);
  });

  test('a second missed day in the same week breaks the current streak', () {
    final result = calculateHabitStreak(
      habit: habit(),
      completions: [completion(monday), completion(monday.addDays(3))],
      today: thursday,
    );
    expect(result.current, 2);
    expect(result.graceDate, monday.addDays(2));
  });

  test('days before the start date are excluded', () {
    final result = calculateHabitStreak(
      habit: habit(),
      completions: [completion(monday.addDays(-1)), completion(monday)],
      today: monday,
    );
    expect(result.totalCompletedDays, 1);
    expect(result.completionPercent, 100);
  });
}
