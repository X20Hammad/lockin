// Durable focus session state and elapsed-time calculations.

import 'package:flutter/foundation.dart';

/// Lifecycle status for a focus session.
enum FocusSessionStatus { running, paused, completed, cancelled }

/// A task-linked or general focus interval.
@immutable
final class FocusSession {
  /// Creates a focus session.
  const FocusSession({
    required this.id,
    required this.status,
    required this.plannedDurationSeconds,
    required this.elapsedSeconds,
    required this.createdAt,
    this.commitmentId,
    this.taskTitle,
    this.startedAt,
    this.endsAt,
    this.completedAt,
  });

  /// Stable session UUID.
  final String id;

  /// Optional selected task UUID.
  final String? commitmentId;

  /// Task title snapshot while the task exists.
  final String? taskTitle;

  /// Current state.
  final FocusSessionStatus status;

  /// Planned session length, constrained to 1 minute through 4 hours.
  final int plannedDurationSeconds;

  /// Previously elapsed time when paused.
  final int elapsedSeconds;

  /// Original session start instant.
  final DateTime? startedAt;

  /// Expected end instant while running.
  final DateTime? endsAt;

  /// Session creation instant.
  final DateTime createdAt;

  /// Completion instant for finished sessions.
  final DateTime? completedAt;

  /// Remaining seconds, derived from UTC end time while running.
  int remainingSeconds(DateTime now) {
    if (status != FocusSessionStatus.running || endsAt == null)
      return plannedDurationSeconds - elapsedSeconds;
    final milliseconds = endsAt!.toUtc().difference(now.toUtc()).inMilliseconds;
    return ((milliseconds + 999) ~/ 1000).clamp(0, plannedDurationSeconds);
  }
}
