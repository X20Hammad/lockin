// Focused tests for reminder timezone resolution and fixed-offset fallback.

import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/features/reminders/data/local_notification_service.dart';

void main() {
  late tz.Location originalLocation;

  setUpAll(tzdata.initializeTimeZones);

  setUp(() {
    originalLocation = tz.local;
  });

  tearDown(() {
    tz.setLocalLocation(originalLocation);
  });

  test('uses the platform IANA timezone when lookup succeeds', () async {
    final service = LocalNotificationService(
      clock: _FixedClock(DateTime.utc(2026, 12, 26, 10)),
      timezoneLookup: () async => 'Asia/Karachi',
    );

    await service.refreshTimezone();

    expect(tz.local.name, 'Asia/Karachi');
  });

  test('falls back to the device fixed offset when lookup throws', () async {
    final service = LocalNotificationService(
      clock: _FixedClock(DateTime.utc(2026, 12, 26, 10)),
      timezoneLookup: () async => throw StateError('lookup unavailable'),
      localOffset: () => const Duration(hours: 5, minutes: 30),
    );

    await service.refreshTimezone();

    expect(tz.local.name, 'Fixed UTC+05:30');
    final scheduled = tz.TZDateTime.from(
      DateTime.utc(2026, 12, 26, 10),
      tz.local,
    );
    expect(scheduled.timeZoneOffset, const Duration(hours: 5, minutes: 30));
    expect(scheduled.hour, 15);
    expect(scheduled.minute, 30);
  });

  test('falls back when the platform returns no timezone identifier', () async {
    final service = LocalNotificationService(
      clock: _FixedClock(DateTime.utc(2026, 12, 26, 10)),
      timezoneLookup: () async => '',
      localOffset: () => const Duration(hours: -3, minutes: -30),
    );

    await service.refreshTimezone();

    expect(tz.local.name, 'Fixed UTC-03:30');
    final scheduled = tz.TZDateTime.from(
      DateTime.utc(2026, 12, 26, 10),
      tz.local,
    );
    expect(scheduled.timeZoneOffset, const Duration(hours: -3, minutes: -30));
    expect(scheduled.hour, 6);
    expect(scheduled.minute, 30);
  });

  test('describes positive, negative, and zero fixed offsets clearly', () {
    expect(
      fixedOffsetTimezone(const Duration(hours: 5, minutes: 30)).name,
      'Fixed UTC+05:30',
    );
    expect(
      fixedOffsetTimezone(const Duration(hours: -3)).name,
      'Fixed UTC-03:00',
    );
    expect(fixedOffsetTimezone(Duration.zero).name, 'UTC');
  });
}

final class _FixedClock implements Clock {
  _FixedClock(this.instant);

  final DateTime instant;

  @override
  DateTime now() => instant;
}
