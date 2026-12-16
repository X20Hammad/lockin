// Tests calendar date arithmetic and recurrence validation/bitmasks.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/domain/commitment.dart';
import 'package:lockin/core/domain/enums.dart';
import 'package:lockin/core/domain/recurrence.dart';

void main() {
  group('CalendarDate', () {
    test('round trips and handles month, year, and leap boundaries', () {
      expect(CalendarDate.parse('2024-02-29').format(), '2024-02-29');
      expect(CalendarDate(2024, 2, 29).addDays(1), CalendarDate(2024, 3, 1));
      expect(CalendarDate(2024, 12, 31).addDays(1), CalendarDate(2025, 1, 1));
      expect(CalendarDate(2025, 1, 1).addDays(-1), CalendarDate(2024, 12, 31));
    });
    test('calculates weekday, difference, comparison, equality, and today from clock', () {
      final first = CalendarDate(2024, 1, 1);
      final second = CalendarDate(2024, 1, 8);
      expect(first.weekday, 1);
      expect(second.weekday, 1);
      expect(first.daysBetween(second), 7);
      expect(first < second, isTrue);
      expect(first, CalendarDate.parse('2024-01-01'));
      expect(
        CalendarDate.today(_FixedClock(DateTime(2030, 4, 5))),
        CalendarDate(2030, 4, 5),
      );
    });
  });

  group('Recurrence', () {
    test('rejects invalid values and round trips every weekday bit', () {
      expect(() => Recurrence.onWeekdays({}), throwsArgumentError);
      expect(() => Recurrence.onWeekdays({8}), throwsArgumentError);
      expect(() => Recurrence.timesPerWeek(0), throwsArgumentError);
      expect(() => Recurrence.everyNDays(1), throwsArgumentError);
      for (var day = 1; day <= 7; day++) {
        final recurrence = Recurrence.onWeekdays({day});
        expect(Recurrence.weekdaysFromMask(recurrence.daysMask!), {day});
      }
    });
  });

  group('Commitment scheduling', () {
    final start = CalendarDate(2024, 1, 1);
    final end = CalendarDate(2024, 1, 7);
    Commitment item(
      Recurrence recurrence, {
      CommitmentStatus status = CommitmentStatus.active,
    }) => Commitment(
      id: 'id',
      type: CommitmentType.habit,
      title: 'Habit',
      startDate: start,
      endDate: end,
      recurrence: recurrence,
      createdAt: DateTime.utc(2024),
      updatedAt: DateTime.utc(2024),
      status: status,
    );
    test('none is never due; all schedules honor inclusive active edges', () {
      expect(item(Recurrence.none()).isDueOn(start), isFalse);
      expect(item(Recurrence.daily()).isDueOn(start), isTrue);
      expect(item(Recurrence.onWeekdays({1})).isDueOn(start), isTrue);
      expect(
        item(Recurrence.onWeekdays({1})).isDueOn(start.addDays(1)),
        isFalse,
      );
      expect(
        item(Recurrence.timesPerWeek(3)).isDueOn(start.addDays(2)),
        isTrue,
      );
      expect(item(Recurrence.everyNDays(2)).isDueOn(start.addDays(2)), isTrue);
      expect(item(Recurrence.everyNDays(2)).isDueOn(start.addDays(1)), isFalse);
      expect(item(Recurrence.daily()).isActiveOn(start.addDays(-1)), isFalse);
      expect(item(Recurrence.daily()).isDueOn(end), isTrue);
      expect(item(Recurrence.daily()).isDueOn(end.addDays(1)), isFalse);
      expect(
        item(
          Recurrence.daily(),
          status: CommitmentStatus.archived,
        ).isActiveOn(start),
        isFalse,
      );
    });
  });
}

final class _FixedClock implements Clock {
  const _FixedClock(this.value);
  final DateTime value;
  @override
  DateTime now() => value;
}
