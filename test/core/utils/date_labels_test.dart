// Tests human-readable labels for relative and distant calendar dates.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/utils/date_labels.dart';

void main() {
  final today = CalendarDate(2025, 11, 14);
  test('labels today, tomorrow, yesterday and upcoming weekdays', () {
    expect(dateLabel(today, today), 'Today');
    expect(dateLabel(today.addDays(1), today), 'Tomorrow');
    expect(dateLabel(today.addDays(-1), today), 'Yesterday');
    expect(dateLabel(today.addDays(2), today), 'Sunday');
    expect(dateLabel(today.addDays(6), today), 'Thursday');
  });
  test('formats same-year and other-year dates', () {
    expect(dateLabel(CalendarDate(2025, 11, 1), today), '1 Nov');
    expect(dateLabel(CalendarDate(2024, 11, 14), today), '14 Nov 2024');
  });
}
