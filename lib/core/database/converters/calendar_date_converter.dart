// Drift converter for ISO-text calendar dates.

import 'package:drift/drift.dart';

import '../../domain/calendar_date.dart';

/// Stores day-level facts as yyyy-MM-dd text rather than timestamps.
class CalendarDateConverter extends TypeConverter<CalendarDate, String> {
  /// Creates a calendar date converter.
  const CalendarDateConverter();
  @override
  CalendarDate fromSql(String fromDb) => CalendarDate.parse(fromDb);
  @override
  String toSql(CalendarDate value) => value.format();
}
