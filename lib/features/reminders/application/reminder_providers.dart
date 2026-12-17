// Riverpod service and repository providers for local reminders.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/database_providers.dart';
import '../data/drift_reminder_repository.dart';
import '../data/local_notification_service.dart';
import '../domain/reminder.dart';
import '../domain/reminder_repository.dart';

/// Local platform notification service.
final localNotificationServiceProvider = Provider<LocalNotificationService>(
  (ref) => LocalNotificationService(clock: ref.watch(clockProvider)),
);

/// Reminder data and notification scheduler.
final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => DriftReminderRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
    ref.watch(localNotificationServiceProvider),
  ),
);

/// Reminder associated with a commitment.
final reminderForCommitmentProvider = FutureProvider.family<Reminder?, String>(
  (ref, id) => ref.watch(reminderRepositoryProvider).getForCommitment(id),
);
