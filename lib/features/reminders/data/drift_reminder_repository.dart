// Drift implementation for reminder settings and bounded notification schedules.

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/database/app_database.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/clock.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/utils/notification_log.dart';
import 'local_notification_service.dart';
import '../domain/reminder.dart';
import '../domain/reminder_repository.dart';

/// Database-backed reminders and their local notification schedules.
final class DriftReminderRepository implements ReminderRepository {
  /// Creates a reminder repository.
  DriftReminderRepository(this.database, this.clock, this.notifications);
  final AppDatabase database;
  final Clock clock;
  final LocalNotificationService notifications;
  static const _uuid = Uuid();
  static const _windowDays = 14;

  Reminder _map(ReminderRow row) => Reminder(
    id: row.id,
    commitmentId: row.commitmentId,
    type: ReminderType.values.byName(row.type),
    enabled: row.enabled,
    scheduledAt: row.scheduledAt?.toUtc(),
    hour: row.hour,
    minute: row.minute,
  );

  @override
  Future<Reminder?> getForCommitment(String id) async {
    final row = await (database.select(
      database.reminders,
    )..where((item) => item.commitmentId.equals(id))).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<Reminder> saveTaskReminder(String taskId, DateTime scheduledAt) async {
    if (!notifications.supportsScheduledNotifications) {
      throw const ValidationException(
        'Scheduled reminders are not supported on this platform.',
      );
    }
    final instant = scheduledAt.toUtc();
    if (!instant.isAfter(clock.now().toUtc())) {
      throw const ValidationException('Choose a reminder time in the future.');
    }
    await _assertCommitment(taskId, CommitmentType.task);
    final reminder = await _save(
      commitmentId: taskId,
      type: ReminderType.oneTime,
      scheduledAt: instant,
    );
    await refreshForCommitment(taskId);
    return reminder;
  }

  @override
  Future<Reminder> saveHabitReminder(
    String habitId,
    int hour,
    int minute,
  ) async {
    if (!notifications.supportsScheduledNotifications) {
      throw const ValidationException(
        'Scheduled reminders are not supported on this platform.',
      );
    }
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw const ValidationException('Choose a valid reminder time.');
    }
    await _assertCommitment(habitId, CommitmentType.habit);
    final reminder = await _save(
      commitmentId: habitId,
      type: ReminderType.habit,
      hour: hour,
      minute: minute,
    );
    await refreshForCommitment(habitId);
    return reminder;
  }

  Future<Reminder> _save({
    required String commitmentId,
    required ReminderType type,
    DateTime? scheduledAt,
    int? hour,
    int? minute,
  }) async {
    final existingRow = await (database.select(
      database.reminders,
    )..where((row) => row.commitmentId.equals(commitmentId))).getSingleOrNull();
    final existing = existingRow == null ? null : _map(existingRow);
    final now = clock.now().toUtc();
    final reminder = Reminder(
      id: existing?.id ?? _uuid.v4(),
      commitmentId: commitmentId,
      type: type,
      enabled: true,
      scheduledAt: scheduledAt,
      hour: hour,
      minute: minute,
    );
    await database
        .into(database.reminders)
        .insertOnConflictUpdate(
          RemindersCompanion.insert(
            id: reminder.id,
            commitmentId: commitmentId,
            type: type.name,
            enabled: const Value(true),
            scheduledAt: Value(scheduledAt),
            hour: Value(hour),
            minute: Value(minute),
            createdAt: existingRow?.createdAt.toUtc() ?? now,
            updatedAt: now,
          ),
        );
    return reminder;
  }

  Future<void> _assertCommitment(String id, CommitmentType type) async {
    final row =
        await (database.select(database.commitments)..where(
              (item) =>
                  item.id.equals(id) &
                  item.type.equals(type.name) &
                  item.status.equals(CommitmentStatus.active.name),
            ))
            .getSingleOrNull();
    if (row == null) {
      throw const NotFoundException('This reminder is no longer available.');
    }
  }

  @override
  Future<void> disable(String commitmentId) async {
    final reminder = await getForCommitment(commitmentId);
    if (reminder == null) return;
    await (database.update(
      database.reminders,
    )..where((row) => row.id.equals(reminder.id))).write(
      RemindersCompanion(
        enabled: const Value(false),
        updatedAt: Value(clock.now().toUtc()),
      ),
    );
    await notifications.cancelPayload('reminder:${reminder.id}:');
  }

  @override
  Future<void> remove(String commitmentId) async {
    final reminder = await getForCommitment(commitmentId);
    if (reminder == null) return;
    await notifications.cancelPayload('reminder:${reminder.id}:');
    await (database.delete(
      database.reminders,
    )..where((row) => row.id.equals(reminder.id))).go();
  }

  @override
  Future<void> refreshForCommitment(String id) async {
    if (!notifications.supportsScheduledNotifications) return;
    final reminder = await getForCommitment(id);
    if (reminder == null) return;
    final prefix = 'reminder:${reminder.id}:';
    await notifications.cancelPayload(prefix);
    if (!reminder.enabled) {
      NotificationLog.info(
        'Reminder ${reminder.id} is disabled; schedules cleared.',
      );
      return;
    }
    final commitment =
        await (database.select(database.commitments)..where(
              (row) =>
                  row.id.equals(id) &
                  row.status.equals(CommitmentStatus.active.name),
            ))
            .getSingleOrNull();
    if (commitment == null) {
      NotificationLog.warn(
        'Reminder ${reminder.id}: commitment $id is missing or inactive; '
        'nothing scheduled.',
      );
      return;
    }
    if (reminder.type == ReminderType.oneTime) {
      if (commitment.type != CommitmentType.task ||
          reminder.scheduledAt == null) {
        NotificationLog.warn(
          'Reminder ${reminder.id} has no valid task schedule; nothing scheduled.',
        );
        return;
      }
      if (reminder.scheduledAt!.isBefore(clock.now().toUtc())) {
        NotificationLog.info(
          'Reminder ${reminder.id}: target time already passed; nothing scheduled.',
        );
        return;
      }
      final completed =
          await (database.select(database.completions)..where(
                (row) =>
                    row.commitmentId.equals(id) &
                    row.status.equals(CompletionStatus.done.name),
              ))
              .getSingleOrNull();
      if (completed != null) {
        NotificationLog.info(
          'Reminder ${reminder.id}: commitment already completed; nothing scheduled.',
        );
        return;
      }
      await notifications.schedule(
        id: _stableId('${reminder.id}:task'),
        at: reminder.scheduledAt!,
        title: 'Task reminder',
        body: 'You planned to complete: ${commitment.title}.',
        payload: '${prefix}task',
      );
      return;
    }
    if (commitment.type == CommitmentType.habit) {
      await _scheduleHabit(reminder, commitment);
    }
  }

  Future<void> _scheduleHabit(Reminder reminder, CommitmentRow habit) async {
    final now = tz.TZDateTime.now(tz.local);
    final today = CalendarDate(now.year, now.month, now.day);
    final monday = today.addDays(1 - today.weekday);
    var scheduled = 0;
    final completionRows =
        await (database.select(database.completions)..where(
              (row) =>
                  row.commitmentId.equals(habit.id) &
                  row.date.isBiggerOrEqualValue(monday.format()) &
                  row.date.isSmallerOrEqualValue(
                    monday.addDays(_windowDays + 7).format(),
                  ) &
                  row.status.equals(CompletionStatus.done.name),
            ))
            .get();
    final completedByWeek = <String, int>{};
    for (final row in completionRows.where(
      (row) => row.count >= habit.targetCount,
    )) {
      final date = CalendarDate.parse(row.date);
      final key = date.addDays(1 - date.weekday).format();
      completedByWeek.update(key, (value) => value + 1, ifAbsent: () => 1);
    }
    final scheduledByWeek = <String, int>{};
    for (var offset = 0; offset < _windowDays; offset++) {
      final date = today.addDays(offset);
      if (date.format().compareTo(habit.startDate) < 0 ||
          (habit.endDate != null &&
              date.format().compareTo(habit.endDate!) > 0)) {
        continue;
      }
      // The generated row exposes recurrenceType as a RecurrenceType enum, so
      // the schedule must match on enum constants, not stored text values.
      final due = switch (habit.recurrenceType) {
        RecurrenceType.daily => true,
        RecurrenceType.weekdays =>
          ((habit.recurrenceDaysMask ?? 0) & (1 << (date.weekday - 1))) != 0,
        RecurrenceType.everyNDays =>
          (CalendarDate.parse(habit.startDate).daysBetween(date) %
                  (habit.recurrenceIntervalDays ?? 1)) ==
              0,
        RecurrenceType.timesPerWeek =>
          (habit.recurrenceTimesPerWeek ?? 0) -
                  (completedByWeek[date.addDays(1 - date.weekday).format()] ??
                      0) -
                  (scheduledByWeek[date.addDays(1 - date.weekday).format()] ??
                      0) >
              0,
        RecurrenceType.none => false,
      };
      if (!due) continue;
      final local = tz.TZDateTime(
        tz.local,
        date.year,
        date.month,
        date.day,
        reminder.hour!,
        reminder.minute!,
      );
      if (!local.isAfter(now)) continue;
      final completion =
          await (database.select(database.completions)..where(
                (row) =>
                    row.commitmentId.equals(habit.id) &
                    row.date.equals(date.format()) &
                    row.status.equals(CompletionStatus.done.name),
              ))
              .getSingleOrNull();
      if (completion != null && completion.count >= habit.targetCount) continue;
      await notifications.schedule(
        id: _stableId('${reminder.id}:${date.format()}'),
        at: local,
        title: 'Habit reminder',
        body: 'Time for your ${habit.title} habit.',
        payload: 'reminder:${reminder.id}:${date.format()}',
      );
      scheduled++;
      if (habit.recurrenceType == RecurrenceType.timesPerWeek) {
        final key = date.addDays(1 - date.weekday).format();
        scheduledByWeek.update(key, (value) => value + 1, ifAbsent: () => 1);
      }
    }
    NotificationLog.info(
      'Scheduled $scheduled habit reminder(s) for "${habit.title}" over the '
      'next $_windowDays days.',
    );
  }

  @override
  Future<void> restoreAll() async {
    if (!notifications.supportsScheduledNotifications) return;
    await notifications.initialize();
    await notifications.refreshTimezone();
    final rows = await (database.select(
      database.reminders,
    )..where((row) => row.enabled.equals(true))).get();
    var restored = 0;
    var failed = 0;
    final keep = <String>{};
    for (final row in rows) {
      keep.add('reminder:${row.id}:');
      try {
        await refreshForCommitment(row.commitmentId);
        restored++;
      } catch (error) {
        failed++;
        NotificationLog.error(
          'Restore failed for reminder ${row.id} (commitment '
          '${row.commitmentId}): $error',
        );
      }
    }
    // Sweep schedules left behind by reminders deleted or disabled while the
    // app was closed. Refreshing first keeps one failure from cancelling the
    // schedules that were restored before it.
    await notifications.cancelPayloadExcept('reminder:', keep);
    NotificationLog.info(
      'Restored $restored/${rows.length} reminder schedule(s) '
      '($failed failed).',
    );
    if (!await notifications.areNotificationsEnabled()) {
      NotificationLog.warn(
        'Notifications are disabled while ${rows.length} reminder(s) are '
        'enabled; open system settings to allow them.',
      );
    }
  }

  @override
  Future<bool> hasEnabledReminders() async {
    final query = database.select(database.reminders)
      ..where((item) => item.enabled.equals(true))
      ..limit(1);
    return await query.getSingleOrNull() != null;
  }

  static int _stableId(String value) {
    var hash = 0x811c9dc5;
    for (final unit in value.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }
}
