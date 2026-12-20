// Repository contract for persisted reminders and scheduled notifications.

import 'reminder.dart';

/// Stores and schedules task and habit reminders.
abstract interface class ReminderRepository {
  /// Reads a reminder associated with one commitment.
  Future<Reminder?> getForCommitment(String commitmentId);

  /// Creates or updates a task's one-time reminder.
  Future<Reminder> saveTaskReminder(String taskId, DateTime scheduledAt);

  /// Creates or updates a habit's daily reminder time.
  Future<Reminder> saveHabitReminder(String habitId, int hour, int minute);

  /// Disables and cancels a reminder without removing its settings.
  Future<void> disable(String commitmentId);

  /// Removes reminder settings for a commitment.
  Future<void> remove(String commitmentId);

  /// Rebuilds scheduled notifications after app start or timezone change.
  Future<void> restoreAll();

  /// Whether at least one reminder is enabled and waiting to be delivered.
  Future<bool> hasEnabledReminders();

  /// Recalculates a habit's rolling reminder window after completion changes.
  Future<void> refreshForCommitment(String commitmentId);
}
