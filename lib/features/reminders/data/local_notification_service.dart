// Initializes and schedules platform local notifications in the device timezone.

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Small wrapper around the local notifications plugin.
final class LocalNotificationService {
  /// Creates a notification service.
  LocalNotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  final Set<int> _pendingIds = {};
  static const _maxPendingNotifications = 60;

  /// Whether this platform can deliver scheduled local notifications.
  bool get supportsScheduledNotifications => !kIsWeb;

  /// Initializes the plugin and current IANA timezone without asking permission.
  Future<void> initialize() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    await refreshTimezone();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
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
          ),
        );
    _pendingIds.addAll(
      (await _plugin.pendingNotificationRequests()).map((request) => request.id),
    );
    _initialized = true;
  }

  /// Refreshes the timezone used to interpret future local schedules.
  Future<void> refreshTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
  }

  /// Requests OS permission only when the user enables a reminder.
  Future<bool> requestPermission() async {
    await initialize();
    final android = await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    if (android != null) return android;
    final ios = await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    return ios ?? false;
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
    if (!local.isAfter(tz.TZDateTime.now(tz.local))) return;
    if (_pendingIds.length >= _maxPendingNotifications && !_pendingIds.contains(id)) {
      throw StateError('The device notification schedule is full.');
    }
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
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    _pendingIds.add(id);
  }

  /// Displays an immediate local notification.
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    await initialize();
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
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  /// Cancels a notification ID.
  Future<void> cancel(int id) async {
    await _plugin.cancel(id: id);
    _pendingIds.remove(id);
  }

  /// Cancels scheduled notifications carrying a matching payload prefix.
  Future<void> cancelPayload(String prefix) async {
    await initialize();
    final pending = await _plugin.pendingNotificationRequests();
    _pendingIds
      ..clear()
      ..addAll(pending.map((request) => request.id));
    for (final request in pending.where(
      (item) => item.payload?.startsWith(prefix) ?? false,
    )) {
      await _plugin.cancel(id: request.id);
      _pendingIds.remove(request.id);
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
