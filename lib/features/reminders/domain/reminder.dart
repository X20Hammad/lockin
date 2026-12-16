// Domain value for a task timestamp or recurring habit reminder.

import 'package:flutter/foundation.dart';

/// Reminder timing mode.
enum ReminderType { oneTime, habit }

/// Persisted reminder settings for a commitment.
@immutable
final class Reminder {
  /// Creates a reminder record.
  const Reminder({
    required this.id,
    required this.commitmentId,
    required this.type,
    required this.enabled,
    this.scheduledAt,
    this.hour,
    this.minute,
  });

  /// Stable reminder UUID.
  final String id;

  /// Related task or habit UUID.
  final String commitmentId;

  /// Timing strategy.
  final ReminderType type;

  /// Whether notifications are enabled.
  final bool enabled;

  /// UTC task notification instant.
  final DateTime? scheduledAt;

  /// Local hour for recurring habits.
  final int? hour;

  /// Local minute for recurring habits.
  final int? minute;
}
