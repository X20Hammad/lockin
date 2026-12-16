// Formats calendar dates relative to today for concise task labels.

import 'package:intl/intl.dart';

import '../domain/calendar_date.dart';

/// Returns Today, Tomorrow, Yesterday, a nearby weekday, or a formatted date.
String dateLabel(CalendarDate date, CalendarDate today) {
  final difference = today.daysBetween(date);
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Tomorrow';
  if (difference == -1) return 'Yesterday';
  if (difference > 1 && difference <= 6) {
    return DateFormat('EEEE')
        .format(DateTime.utc(date.year, date.month, date.day));
  }
  final format = date.year == today.year ? 'd MMM' : 'd MMM yyyy';
  return DateFormat(format)
      .format(DateTime.utc(date.year, date.month, date.day));
}
