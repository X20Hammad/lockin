// Coordinates timestamp-based focus timing, recovery, and completion alerts.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../../core/domain/clock.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/utils/notification_log.dart';
import '../../reminders/application/reminder_providers.dart';
import '../../reminders/data/local_notification_service.dart';
import '../data/drift_focus_repository.dart';
import '../application/focus_blocking_providers.dart';
import '../data/focus_blocking_platform.dart';
import '../domain/focus_repository.dart';
import '../domain/focus_session.dart';
import '../../gamification/data/gamification_service.dart';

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
    this.blockingWarning,
  });

  /// Current active session.
  final FocusSession? session;

  /// Remaining seconds at the last controller tick.
  final int remainingSeconds;

  /// Friendly error after a failed operation.
  final String? error;

  /// Warning when the native blocker could not be synchronized.
  final String? blockingWarning;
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
  FocusBlockingPlatform get _blocking =>
      ref.read(focusBlockingPlatformProvider);
  GamificationService get _gamification =>
      ref.read(gamificationServiceProvider);

  /// Restores a session and synchronizes its native blocking state.
  Future<void> restore() async {
    try {
      final persistedActive = await _repository.getActive();
      state = FocusControllerState(
        session: persistedActive,
        remainingSeconds: persistedActive?.remainingSeconds(_clock.now()) ?? 0,
      );
      _ensureTicker(persistedActive);

      final pendingEndId = await _readPendingEarlyEnd();
      if (pendingEndId != null && persistedActive?.id == pendingEndId) {
        try {
          await _notifications.cancelPayload('focus:$pendingEndId:');
        } catch (error) {
          NotificationLog.error(
            'Cancelling focus notification after native early end failed: $error',
          );
        }
        final completed = await _repository.finish(pendingEndId);
        await _gamification.awardFocus(pendingEndId);
        await _clearPendingEarlyEnd(pendingEndId);
        state = FocusControllerState(
          session: completed,
          remainingSeconds: completed.remainingSeconds(_clock.now()),
        );
        _ensureTicker(completed);
        await _syncBlocking(completed);
        return;
      }
      if (pendingEndId != null) {
        await _clearPendingEarlyEnd(pendingEndId);
      }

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
      await _syncBlocking(visibleSession);
      if (session?.status == FocusSessionStatus.running) {
        await _scheduleCompletion(session!);
      }
      if (expired != null) {
        await _gamification.awardFocus(expired.id);
        try {
          await _notifications.show(
            id: _notifications.notificationId('focus:${expired.id}'),
            title: 'Focus session complete',
            body: 'Your focus session has ended.',
            payload: 'focus:${expired.id}:complete',
          );
        } catch (error) {
          // The session state is complete even if the OS cannot notify.
          NotificationLog.error(
            'Showing focus completion notification failed: $error',
          );
        }
      }
    } catch (error) {
      NotificationLog.error('Focus restore failed: $error');
      state = FocusControllerState(
        session: state.session,
        remainingSeconds: state.remainingSeconds,
        error: 'Could not restore the focus session.',
        blockingWarning:
            error is PlatformException || error is MissingPluginException
            ? 'Could not verify app-blocking state. Check Focus settings and retry.'
            : state.blockingWarning,
      );
    }
  }

  Future<String?> _readPendingEarlyEnd() async {
    try {
      return await _blocking.pendingEarlyEndSessionId();
    } on PlatformException catch (error) {
      NotificationLog.error('Reading native early-end request failed: $error');
      rethrow;
    } on MissingPluginException catch (error) {
      NotificationLog.error('Reading native early-end request failed: $error');
      rethrow;
    }
  }

  Future<void> _clearPendingEarlyEnd(String sessionId) async {
    try {
      await _blocking.clearPendingEarlyEnd(sessionId);
    } on PlatformException catch (error) {
      NotificationLog.error('Clearing native early-end request failed: $error');
    } on MissingPluginException catch (error) {
      NotificationLog.error('Clearing native early-end request failed: $error');
    }
  }

  Future<void> _writeNativeBlockingState(FocusSession? session) {
    if (session == null ||
        session.status != FocusSessionStatus.running ||
        session.endsAt == null ||
        session.remainingSeconds(_clock.now()) <= 0) {
      return _blocking.setFocusSession(
        active: false,
        sessionId: null,
        endsAtEpochMillis: null,
      );
    }
    return _blocking.setFocusSession(
      active: true,
      sessionId: session.id,
      endsAtEpochMillis: session.endsAt!.toUtc().millisecondsSinceEpoch,
    );
  }

  Future<void> _syncBlocking(FocusSession? session) async {
    try {
      await _writeNativeBlockingState(session);
      state = FocusControllerState(
        session: state.session,
        remainingSeconds: state.remainingSeconds,
        error: state.error,
      );
    } on PlatformException catch (error) {
      _setBlockingWarning(error);
    } on MissingPluginException catch (error) {
      _setBlockingWarning(error);
    }
    ref.invalidate(focusBlockingStatusProvider);
    ref.invalidate(gamificationSnapshotProvider);
  }

  void _setBlockingWarning(Object error) {
    NotificationLog.error(
      'Synchronizing the native Focus blocker failed: $error',
    );
    state = FocusControllerState(
      session: state.session,
      remainingSeconds: state.remainingSeconds,
      error: state.error,
      blockingWarning:
          'App blocking could not be synchronized. Check Focus settings.',
    );
  }

  /// Starts a task-linked or general focus session.
  Future<void> start(int seconds, {String? taskId}) async => _run(() async {
    final session = await _repository.start(
      durationSeconds: seconds,
      commitmentId: taskId,
    );
    state = FocusControllerState(session: session, remainingSeconds: seconds);
    _ensureTicker(session);
    await _syncBlocking(session);
    await _scheduleCompletion(session);
  });

  /// Pauses the active timer and cancels its pending alert.
  Future<void> pause() async => _run(() async {
    final session = state.session!;
    await _writeNativeBlockingState(null);
    final paused = await _repository.pause(session.id);
    try {
      await _notifications.cancelPayload('focus:${session.id}:');
    } catch (error) {
      // State changes remain authoritative over OS notifications.
      NotificationLog.error('Cancelling focus notification failed: $error');
    }
    state = FocusControllerState(
      session: paused,
      remainingSeconds: paused.remainingSeconds(_clock.now()),
    );
    _ensureTicker(paused);
    ref.invalidate(focusBlockingStatusProvider);
  });

  /// Resumes the stored remaining duration.
  Future<void> resume() async => _run(() async {
    final session = await _repository.resume(state.session!.id);
    state = FocusControllerState(
      session: session,
      remainingSeconds: session.remainingSeconds(_clock.now()),
    );
    _ensureTicker(session);
    await _syncBlocking(session);
    await _scheduleCompletion(session);
  });

  /// Finishes early without completing the associated task.
  Future<void> finish() async => _run(() async {
    final session = state.session!;
    final completed = await _repository.finish(session.id);
    await _gamification.awardFocus(session.id);
    state = FocusControllerState(
      session: completed,
      remainingSeconds: completed.remainingSeconds(_clock.now()),
    );
    _ensureTicker(completed);
    try {
      await _notifications.cancelPayload('focus:${session.id}:');
    } catch (error) {
      // State changes remain authoritative over OS notifications.
      NotificationLog.error('Cancelling focus notification failed: $error');
    }
    await _syncBlocking(completed);
  });

  /// Cancels the session and retains its history.
  Future<void> cancel() async => _run(() async {
    final session = state.session!;
    final cancelled = await _repository.cancel(session.id);
    state = FocusControllerState(session: cancelled);
    _ensureTicker(cancelled);
    try {
      await _notifications.cancelPayload('focus:${session.id}:');
    } catch (error) {
      // State changes remain authoritative over OS notifications.
      NotificationLog.error('Cancelling focus notification failed: $error');
    }
    await _syncBlocking(cancelled);
  });

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on Exception catch (error) {
      final session = state.session;
      if (session?.status == FocusSessionStatus.running ||
          session?.status == FocusSessionStatus.paused) {
        await _syncBlocking(session);
      }
      state = FocusControllerState(
        session: state.session,
        remainingSeconds: state.remainingSeconds,
        error: error is ValidationException
            ? error.message
            : 'The focus timer could not be updated.',
        blockingWarning: state.blockingWarning,
      );
    }
  }

  Future<void> _scheduleCompletion(FocusSession session) async {
    if (!_notifications.supportsScheduledNotifications ||
        session.endsAt == null)
      return;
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
          } catch (error) {
            // Timer completion is independent of OS notification cleanup.
            NotificationLog.error(
              'Cancelling focus notification during completion failed: $error',
            );
          }
          try {
            await _notifications.show(
              id: _notifications.notificationId('focus:${session.id}'),
              title: 'Focus session complete',
              body: 'Your focus session has ended.',
              payload: 'focus:${session.id}:complete',
            );
          } catch (error) {
            // The timer must finish even when notifications are unavailable.
            NotificationLog.error(
              'Showing focus completion notification failed: $error',
            );
          }
          state = FocusControllerState(session: completed);
          await _gamification.awardFocus(session.id);
          _ensureTicker(completed);
          await _syncBlocking(completed);
          return;
        }
      } finally {
        _completing = false;
      }
    }
    state = FocusControllerState(session: session, remainingSeconds: remaining);
  }
}
