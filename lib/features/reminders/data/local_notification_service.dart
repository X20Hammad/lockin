// Initializes and schedules platform local notifications in the device timezone.

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/domain/clock.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/utils/notification_log.dart';

/// Looks up the platform IANA timezone identifier.
typedef TimezoneIdentifierLookup = Future<String?> Function();

/// Reads the device's current local UTC offset.
typedef LocalUtcOffsetReader = Duration Function();

/// Builds a fixed-offset timezone location with a clear human-readable name.
tz.Location fixedOffsetTimezone(Duration offset) {
  final totalMinutes = offset.inMinutes;
  final absMinutes = totalMinutes.abs();
  final hours = (absMinutes ~/ 60).toString().padLeft(2, '0');
  final minutes = (absMinutes % 60).toString().padLeft(2, '0');
  if (totalMinutes == 0) {
    return tz.Location('UTC', const <int>[], const <int>[], const <tz.TimeZone>[
      tz.TimeZone(Duration.zero, isDst: false, abbreviation: 'UTC'),
    ]);
  }
  final sign = totalMinutes < 0 ? '-' : '+';
  final abbreviation = 'UTC$sign$hours:$minutes';
  return tz.Location(
    'Fixed $abbreviation',
    const <int>[],
    const <int>[],
    <tz.TimeZone>[
      tz.TimeZone(offset, isDst: false, abbreviation: abbreviation),
    ],
  );
}

/// Small wrapper around the local notifications plugin.
final class LocalNotificationService {
  /// Creates a notification service.
  LocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    Clock? clock,
    this.timezoneLookup,
    this.localOffset,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _clock = clock ?? const SystemClock();
  final FlutterLocalNotificationsPlugin _plugin;
  final Clock _clock;
  final TimezoneIdentifierLookup? timezoneLookup;
  final LocalUtcOffsetReader? localOffset;
  bool _initialized = false;
  final Set<int> _pendingIds = {};
  // Habit windows alone need up to 14 slots per habit, so the previous limit
  // of 60 starved later schedules. Android holds a few hundred alarms safely.
  static const _maxPendingNotifications = 300;

  /// Whether this platform can deliver scheduled local notifications.
  bool get supportsScheduledNotifications => !kIsWeb;

  /// Initializes the plugin and current IANA timezone without asking permission.
  Future<void> initialize() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    await refreshTimezone();
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) => NotificationLog.info(
          'Notification opened (payload: ${response.payload}).',
        ),
      );
    } catch (error) {
      NotificationLog.error('Plugin initialization failed: $error');
      rethrow;
    }
    await _createChannel();
    await _refreshPendingIds();
    _initialized = true;
    NotificationLog.info(
      'Initialized (timezone: ${tz.local.name}, pending: ${_pendingIds.length}).',
    );
    if (!await areNotificationsEnabled()) {
      NotificationLog.warn(
        'Notifications are disabled; scheduled reminders cannot be delivered.',
      );
    }
  }

  /// Creates the shared reminder channel with sound and vibration enabled.
  Future<void> _createChannel() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              'lockin_reminders',
              'Lockin reminders',
              description: 'Task, habit, and focus notifications',
              importance: Importance.defaultImportance,
              playSound: true,
              enableVibration: true,
            ),
          );
    } catch (error) {
      NotificationLog.error('Creating the notification channel failed: $error');
    }
  }

  /// Refreshes the timezone used to interpret future local schedules.
  Future<void> refreshTimezone() async {
    try {
      final identifier = await (timezoneLookup?.call() ?? _platformTimezone());
      if (identifier == null || identifier.isEmpty) {
        throw StateError('Platform returned no timezone identifier.');
      }
      final location = tz.getLocation(identifier);
      tz.setLocalLocation(location);
      NotificationLog.info('Timezone set to ${location.name}.');
    } catch (error) {
      final location = _fallbackLocation();
      tz.setLocalLocation(location);
      NotificationLog.warn(
        'Timezone lookup failed ($error); using ${location.name} '
        '(UTC offset ${_formatOffset(_localOffsetValue())}) so reminders '
        'keep their wall-clock time.',
      );
    }
  }

  Future<String?> _platformTimezone() async =>
      (await FlutterTimezone.getLocalTimezone()).identifier;

  Duration _localOffsetValue() =>
      localOffset?.call() ?? _clock.now().timeZoneOffset;

  String _formatOffset(Duration offset) {
    final totalMinutes = offset.inMinutes;
    final absMinutes = totalMinutes.abs();
    final hours = (absMinutes ~/ 60).toString().padLeft(2, '0');
    final minutes = (absMinutes % 60).toString().padLeft(2, '0');
    final sign = totalMinutes < 0 ? '-' : '+';
    return '$sign$hours:$minutes';
  }

  /// Builds a fixed-offset location from the device's current UTC offset so
  /// reminders keep wall-clock time when the IANA lookup fails.
  tz.Location _fallbackLocation() => fixedOffsetTimezone(_localOffsetValue());

  /// Requests OS permission only when the user enables a reminder.
  Future<bool> requestPermission() async {
    if (!supportsScheduledNotifications) return false;
    await initialize();
    NotificationLog.info('Requesting notification permission.');
    try {
      final android = await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      if (android != null) {
        NotificationLog.info('Notification permission granted: $android.');
        return android;
      }
      final ios = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      if (ios != null) {
        NotificationLog.info('iOS notification permission granted: $ios.');
        return ios;
      }
      NotificationLog.warn('No notification permission API on this platform.');
      return false;
    } catch (error) {
      NotificationLog.error('Permission request failed: $error');
      return await areNotificationsEnabled();
    }
  }

  /// Reports whether the OS currently allows this app to post notifications.
  Future<bool> areNotificationsEnabled() async {
    if (kIsWeb) return false;
    try {
      final android = await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.areNotificationsEnabled();
      if (android != null) return android;
      final ios = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.checkPermissions();
      if (ios != null) return ios.isEnabled || ios.isProvisionalEnabled;
      return true;
    } catch (error) {
      NotificationLog.error('Permission status check failed: $error');
      return true;
    }
  }

  /// Opens the system screen where the user can grant notification permission.
  Future<void> openNotificationSettings() async {
    try {
      await _plugin.openAppNotificationSettings();
      NotificationLog.info('Opened system notification settings.');
    } catch (error) {
      NotificationLog.error('Could not open notification settings: $error');
    }
  }

  /// Schedules one notification using a stable caller-supplied ID.
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    required String payload,
  }) async {
    await initialize();
    final local = tz.TZDateTime.from(at.toLocal(), tz.local);
    final now = tz.TZDateTime.now(tz.local);
    if (!local.isAfter(now)) {
      NotificationLog.warn(
        'Skipped schedule id=$id: ${local.toIso8601String()} is not in the '
        'future (payload: $payload).',
      );
      return;
    }
    await _refreshPendingIds();
    if (_pendingIds.length >= _maxPendingNotifications &&
        !_pendingIds.contains(id)) {
      NotificationLog.error(
        'Schedule rejected id=$id: $_maxPendingNotifications pending '
        'notifications are already queued (payload: $payload).',
      );
      throw const ValidationException(
        'Too many reminders are scheduled. Remove a few reminders and try again.',
      );
    }
    if (!await areNotificationsEnabled()) {
      NotificationLog.warn(
        'Scheduling id=$id while notifications are disabled; it can only '
        'deliver after permission is granted (payload: $payload).',
      );
    }
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        payload: payload,
        scheduledDate: local,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'lockin_reminders',
            'Lockin reminders',
            channelDescription: 'Task, habit, and focus notifications',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            visibility: NotificationVisibility.public,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        // Inexact alarms need no exact-alarm permission on Android 14+ and
        // still fire in idle mode within a few minutes of the target time.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      _pendingIds.add(id);
      NotificationLog.info(
        'Scheduled id=$id at ${local.toIso8601String()} (${tz.local.name}) '
        '(payload: $payload).',
      );
    } catch (error) {
      NotificationLog.error(
        'Scheduling failed id=$id (payload: $payload): $error',
      );
      rethrow;
    }
  }

  /// Displays an immediate local notification.
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    await initialize();
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'lockin_reminders',
            'Lockin reminders',
            channelDescription: 'Task, habit, and focus notifications',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            visibility: NotificationVisibility.public,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
      NotificationLog.info('Shown id=$id (payload: $payload).');
    } catch (error) {
      NotificationLog.error(
        'Showing id=$id failed (payload: $payload): $error',
      );
      rethrow;
    }
  }

  /// Cancels a notification ID.
  Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id: id);
      NotificationLog.info('Cancelled id=$id.');
    } catch (error) {
      NotificationLog.error('Cancelling id=$id failed: $error');
      rethrow;
    } finally {
      _pendingIds.remove(id);
    }
  }

  /// Cancels scheduled notifications carrying a matching payload prefix.
  Future<void> cancelPayload(String prefix) =>
      cancelPayloadExcept(prefix, const {});

  /// Cancels scheduled notifications that start with [prefix] but with none of
  /// the retained [keepPrefixes], leaving everything else untouched.
  Future<void> cancelPayloadExcept(
    String prefix,
    Set<String> keepPrefixes,
  ) async {
    await initialize();
    final pending = await _plugin.pendingNotificationRequests();
    _pendingIds
      ..clear()
      ..addAll(pending.map((request) => request.id));
    var cancelled = 0;
    for (final request in pending) {
      final payload = request.payload;
      if (payload == null || !payload.startsWith(prefix)) continue;
      if (keepPrefixes.any(payload.startsWith)) continue;
      await _plugin.cancel(id: request.id);
      _pendingIds.remove(request.id);
      cancelled++;
    }
    NotificationLog.info(
      'Cancelled $cancelled scheduled notification(s) matching "$prefix".',
    );
  }

  /// Re-reads the OS pending queue so capacity checks use live data.
  Future<void> _refreshPendingIds() async {
    try {
      final pending = await _plugin.pendingNotificationRequests();
      _pendingIds
        ..clear()
        ..addAll(pending.map((request) => request.id));
    } catch (error) {
      NotificationLog.error('Reading pending notifications failed: $error');
    }
  }

  /// Produces a repeatable positive notification ID for one logical event.
  int notificationId(String value) {
    var hash = 0x811c9dc5;
    for (final unit in value.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }
}
