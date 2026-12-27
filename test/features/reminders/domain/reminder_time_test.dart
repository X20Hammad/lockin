// Focused tests for one-time task reminder time validation.

import 'package:flutter_test/flutter_test.dart';

import 'package:lockin/features/reminders/domain/reminder_time.dart';

void main() {
  final now = DateTime(2026, 12, 26, 16, 48);

  test('allows an unset reminder', () {
    expect(validateTaskReminderTime(null, now), isNull);
  });

  test('allows a reminder after the current time', () {
    expect(
      validateTaskReminderTime(now.add(const Duration(minutes: 1)), now),
      isNull,
    );
  });

  test('rejects reminders at or before the current time', () {
    expect(validateTaskReminderTime(now, now), reminderMustBeFutureMessage);
    expect(
      validateTaskReminderTime(now.subtract(const Duration(seconds: 1)), now),
      reminderMustBeFutureMessage,
    );
  });
}
