// Immutable local calendar day value, independent of time-zone instants.

import 'clock.dart';

/// A day represented by its local calendar year, month, and day.
final class CalendarDate implements Comparable<CalendarDate> {
  /// Creates a validated calendar date.
  CalendarDate(this.year, this.month, this.day) {
    final normalized = DateTime.utc(year, month, day);
    if (normalized.year != year ||
        normalized.month != month ||
        normalized.day != day) {
      throw ArgumentError('Invalid calendar date: $year-$month-$day');
    }
  }

  /// Creates a date from the local date components of [dateTime].
  factory CalendarDate.fromDateTime(DateTime dateTime) =>
      CalendarDate(dateTime.year, dateTime.month, dateTime.day);

  /// Parses an ISO yyyy-MM-dd date.
  factory CalendarDate.parse(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) throw FormatException('Expected yyyy-MM-dd', value);
    try {
      return CalendarDate(
        int.parse(match[1]!),
        int.parse(match[2]!),
        int.parse(match[3]!),
      );
    } on ArgumentError {
      throw FormatException('Invalid calendar date', value);
    }
  }

  /// Returns the current local date using [clock].
  factory CalendarDate.today(Clock clock) =>
      CalendarDate.fromDateTime(clock.now());

  /// Calendar year.
  final int year;

  /// Calendar month from 1 through 12.
  final int month;

  /// Day of month.
  final int day;

  /// Weekday where Monday is 1 and Sunday is 7.
  int get weekday => DateTime.utc(year, month, day).weekday;

  /// Returns an ISO yyyy-MM-dd representation.
  String format() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  /// Adds [count] calendar days.
  CalendarDate addDays(int count) {
    final result = DateTime.utc(year, month, day).add(Duration(days: count));
    return CalendarDate(result.year, result.month, result.day);
  }

  /// Number of calendar days from this date to [other].
  int daysBetween(CalendarDate other) => DateTime.utc(
    other.year,
    other.month,
    other.day,
  ).difference(DateTime.utc(year, month, day)).inDays;

  @override
  int compareTo(CalendarDate other) => format().compareTo(other.format());

  /// Whether this date precedes [other].
  bool operator <(CalendarDate other) => compareTo(other) < 0;

  /// Whether this date precedes or equals [other].
  bool operator <=(CalendarDate other) => compareTo(other) <= 0;

  /// Whether this date follows [other].
  bool operator >(CalendarDate other) => compareTo(other) > 0;

  /// Whether this date follows or equals [other].
  bool operator >=(CalendarDate other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is CalendarDate &&
      year == other.year &&
      month == other.month &&
      day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => 'CalendarDate(${format()})';
}
