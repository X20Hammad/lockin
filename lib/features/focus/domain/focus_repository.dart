// Repository contract for focus session lifecycle and history.

import 'focus_session.dart';
import '../../../core/domain/calendar_date.dart';

/// Persists and recovers focus sessions.
abstract interface class FocusRepository {
  /// Streams the current running or paused session.
  Stream<FocusSession?> watchActive();

  /// Streams recent completed and cancelled session history.
  Stream<List<FocusSession>> watchHistory();

  /// Watches completed sessions whose completion day is inside the range.
  Stream<List<FocusSession>> watchCompletedInRange(
    CalendarDate from,
    CalendarDate to,
  );

  /// Loads the current running or paused session.
  Future<FocusSession?> getActive();

  /// Starts a session and rejects a second active timer.
  Future<FocusSession> start({
    required int durationSeconds,
    String? commitmentId,
  });

  /// Pauses a running session while preserving its remaining duration.
  Future<FocusSession> pause(String id);

  /// Resumes a paused session using a new expected end instant.
  Future<FocusSession> resume(String id);

  /// Marks the session completed, including early finish.
  Future<FocusSession> finish(String id);

  /// Marks an active session cancelled.
  Future<FocusSession> cancel(String id);

  /// Completes an expired running session after background recovery.
  Future<FocusSession?> completeIfExpired();
}
