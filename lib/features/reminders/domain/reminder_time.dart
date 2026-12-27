// Pure validation for one-time task reminder times.

/// Message shown when a reminder is not scheduled in the future.
const String reminderMustBeFutureMessage =
    'Choose a reminder time in the future.';

/// Returns an error when [reminderAt] is null or not after [now].
String? validateTaskReminderTime(DateTime? reminderAt, DateTime now) {
  if (reminderAt == null) return null;
  if (!reminderAt.isAfter(now)) return reminderMustBeFutureMessage;
  return null;
}
