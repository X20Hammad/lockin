// Validated recurrence value object and weekday bitmask conversions.

import 'enums.dart';

/// Recurrence rule and its optional schedule parameters.
final class Recurrence {
  /// Creates a recurrence value after validating its parameters.
  Recurrence({
    required this.type,
    Set<int> daysOfWeek = const {},
    this.timesPerWeek,
    this.intervalDays,
  }) : daysOfWeek = Set.unmodifiable(daysOfWeek) {
    if (this.daysOfWeek.any((day) => day < 1 || day > 7)) {
      throw ArgumentError.value(
        daysOfWeek,
        'daysOfWeek',
        'Weekdays must be 1 through 7',
      );
    }
    if (type == RecurrenceType.weekdays && this.daysOfWeek.isEmpty) {
      throw ArgumentError('Weekday recurrence requires at least one weekday');
    }
    if (type == RecurrenceType.timesPerWeek &&
        (timesPerWeek == null || timesPerWeek! < 1 || timesPerWeek! > 7)) {
      throw ArgumentError.value(
        timesPerWeek,
        'timesPerWeek',
        'Must be from 1 through 7',
      );
    }
    if (type == RecurrenceType.everyNDays &&
        (intervalDays == null || intervalDays! < 2)) {
      throw ArgumentError.value(
        intervalDays,
        'intervalDays',
        'Must be at least 2',
      );
    }
  }

  /// Creates a non-recurring value.
  factory Recurrence.none() => Recurrence(type: RecurrenceType.none);

  /// Creates a daily recurrence.
  factory Recurrence.daily() => Recurrence(type: RecurrenceType.daily);

  /// Creates a weekday recurrence for [days].
  factory Recurrence.onWeekdays(Set<int> days) =>
      Recurrence(type: RecurrenceType.weekdays, daysOfWeek: days);

  /// Creates an eligible-day schedule with a weekly quota.
  factory Recurrence.timesPerWeek(int count) =>
      Recurrence(type: RecurrenceType.timesPerWeek, timesPerWeek: count);

  /// Creates a recurrence every [days] calendar days.
  factory Recurrence.everyNDays(int days) =>
      Recurrence(type: RecurrenceType.everyNDays, intervalDays: days);

  /// Recurrence kind.
  final RecurrenceType type;

  /// Selected weekdays, Monday 1 through Sunday 7.
  final Set<int> daysOfWeek;

  /// Weekly completion quota, if applicable.
  final int? timesPerWeek;

  /// Interval in days, if applicable.
  final int? intervalDays;

  /// Encodes selected weekdays using bit 0 for Monday.
  int? get daysMask => type == RecurrenceType.weekdays
      ? daysOfWeek.fold<int>(0, (mask, day) => mask | (1 << (day - 1)))
      : null;

  /// Decodes the weekday bitmask (bit 0 is Monday).
  static Set<int> weekdaysFromMask(int mask) => Set.unmodifiable(
    List<int>.generate(
      7,
      (index) => index + 1,
    ).where((day) => mask & (1 << (day - 1)) != 0),
  );

  @override
  bool operator ==(Object other) =>
      other is Recurrence &&
      type == other.type &&
      _setEquals(daysOfWeek, other.daysOfWeek) &&
      timesPerWeek == other.timesPerWeek &&
      intervalDays == other.intervalDays;

  @override
  int get hashCode => Object.hash(
    type,
    Object.hashAll(daysOfWeek.toList()..sort()),
    timesPerWeek,
    intervalDays,
  );

  @override
  String toString() =>
      'Recurrence(type: $type, daysOfWeek: $daysOfWeek, timesPerWeek: $timesPerWeek, intervalDays: $intervalDays)';

  static bool _setEquals(Set<int> a, Set<int> b) =>
      a.length == b.length && a.containsAll(b);
}
