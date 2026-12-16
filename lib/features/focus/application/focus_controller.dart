// Coordinates timestamp-based focus timing, recovery, and completion alerts.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/database_providers.dart';
import '../../reminders/application/reminder_providers.dart';
import '../../reminders/data/local_notification_service.dart';
import '../data/drift_focus_repository.dart';
import '../domain/focus_repository.dart';
import '../domain/focus_session.dart';

/// Focus repository backed by the shared Drift database.
final focusRepositoryProvider = Provider<FocusRepository>(
  (ref) => DriftFocusRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

/// UI state derived from the persisted focus session and current clock.
final class FocusControllerState {
  /// Creates controller state.
  const FocusControllerState({
    this.session,
    this.remainingSeconds = 0,
    this.error,
  });

  /// Current active session.
  final FocusSession? session;

  /// Remaining seconds at the last controller tick.
  final int remainingSeconds;

  /// Friendly error after a failed operation.
  final String? error;
}

/// Focus timer lifecycle controller and app-resume observer.
final class FocusController extends Notifier<FocusControllerState> {
  Timer? _ticker;
  bool _completing = false;
  @override
  FocusControllerState build() {
    ref.onDispose(() => _ticker?.cancel());
    return const FocusControllerState();
  }

  void _ensureTicker(FocusSession? session) {
    if (session?.status == FocusSessionStatus.running) {
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  FocusRepository get _repository => ref.read(focusRepositoryProvider);
  Clock get _clock => ref.read(clockProvider);
  LocalNotificationService get _notifications =>
      ref.read(localNotificationServiceProvider);

  /// Restores a paused/running session and finishes sessions expired in background.
  Future<void> restore() async {
    try {
      final expired = await _repository.completeIfExpired();
      await _notifications.cancelPayload('focus:');
      final session = await _repository.getActive();
      final visibleSession = expired ?? session;
      state = FocusControllerState(
        session: visibleSession,
        remainingSeconds: visibleSession?.remainingSeconds(_clock.now()) ?? 0,
      );
      _ensureTicker(visibleSession);
      _ensureTicker(session);
      if (session?.status == FocusSessionStatus.running)
        await _scheduleCompletion(session!);
      if (expired != null) {
        try {
          await _notifications.show(
            id: _notifications.notificationId('focus:${expired.id}'),
            title: 'Focus session complete',
            body: 'Your focus session has ended.',
            payload: 'focus:${expired.id}:complete',
          );
        } catch (_) {
          /* The session state is complete even if the OS cannot notify. */
        }
      }
    } catch (_) {
      state = FocusControllerState(
        session: state.session,
        remainingSeconds: state.remainingSeconds,
        error: 'Could not restore the focus session.',
      );
    }
  }

  /// Starts a task-linked or general focus session.
  Future<void> start(int seconds, {String? taskId}) async => _run(() async {
    final session = await _repository.start(
      durationSeconds: seconds,
      commitmentId: taskId,
    );
    state = FocusControllerState(session: session, remainingSeconds: seconds);
    _ensureTicker(session);
    await _scheduleCompletion(session);
  });

  /// Pauses the active timer and cancels its pending alert.
  Future<void> pause() async => _run(() async {
    final session = state.session!;
    final paused = await _repository.pause(session.id);
    try {
      await _notifications.cancelPayload('focus:${session.id}:');
    } catch (_) {
      /* State changes remain authoritative over OS notifications. */
    }
    state = FocusControllerState(
      session: paused,
      remainingSeconds: paused.remainingSeconds(_clock.now()),
    );
    _ensureTicker(paused);
  });

  /// Resumes the stored remaining duration.
  Future<void> resume() async => _run(() async {
    final session = await _repository.resume(state.session!.id);
    state = FocusControllerState(
      session: session,
      remainingSeconds: session.remainingSeconds(_clock.now()),
    );
    _ensureTicker(session);
    await _scheduleCompletion(session);
  });

  /// Finishes early without completing the associated task.
  Future<void> finish() async => _run(() async {
    final session = state.session!;
    final completed = await _repository.finish(session.id);
    try {
      await _notifications.cancelPayload('focus:${session.id}:');
    } catch (_) {
      /* State changes remain authoritative over OS notifications. */
    }
    state = FocusControllerState(
      session: completed,
      remainingSeconds: completed.remainingSeconds(_clock.now()),
    );
    _ensureTicker(completed);
  });

  /// Cancels the session and retains its history.
  Future<void> cancel() async => _run(() async {
    final session = state.session!;
    try {
      await _notifications.cancelPayload('focus:${session.id}:');
    } catch (_) {
      /* State changes remain authoritative over OS notifications. */
    }
    final cancelled = await _repository.cancel(session.id);
    state = FocusControllerState(session: cancelled);
    _ensureTicker(cancelled);
  });

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on Exception catch (error) {
      state = FocusControllerState(
        session: state.session,
        remainingSeconds: state.remainingSeconds,
        error: error is ValidationException
            ? error.message
            : 'The focus timer could not be updated.',
      );
    }
  }

  Future<void> _scheduleCompletion(FocusSession session) async {
    if (!_notifications.supportsScheduledNotifications || session.endsAt == null) return;
    await _notifications.schedule(
      id: _notifications.notificationId('focus:${session.id}'),
      at: session.endsAt!,
      title: 'Focus session complete',
      body: 'Your focus session has ended.',
      payload: 'focus:${session.id}:complete',
    );
  }

  Future<void> _tick() async {
    if (_completing) return;
    final session = state.session;
    if (session == null || session.status != FocusSessionStatus.running) return;
    final remaining = session.remainingSeconds(_clock.now());
    if (remaining <= 0) {
      _completing = true;
      try {
        final completed = await _repository.completeIfExpired();
        if (completed != null) {
          try {
            await _notifications.cancelPayload('focus:${session.id}:');
          } catch (_) {
            /* Timer completion is independent of OS notification cleanup. */
          }
          try {
            await _notifications.show(
              id: _notifications.notificationId('focus:${session.id}'),
              title: 'Focus session complete',
              body: 'Your focus session has ended.',
              payload: 'focus:${session.id}:complete',
            );
          } catch (_) {
            /* The timer must finish even when notifications are unavailable. */
          }
          state = FocusControllerState(session: completed);
          _ensureTicker(completed);
          return;
        }
      } finally {
        _completing = false;
      }
    }
    state = FocusControllerState(session: session, remainingSeconds: remaining);
  }
}
