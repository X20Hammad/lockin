// Widget tests for the Quiet Ledger Focus screen.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/providers/clock_provider.dart';
import 'package:lockin/core/providers/shared_preferences_provider.dart';
import 'package:lockin/core/theme/app_theme.dart';
import 'package:lockin/core/widgets/lockin_components.dart';
import 'package:lockin/core/widgets/lockin_page.dart';
import 'package:lockin/features/focus/application/focus_blocking_providers.dart';
import 'package:lockin/features/focus/application/focus_controller.dart';
import 'package:lockin/features/focus/application/focus_providers.dart';
import 'package:lockin/features/focus/domain/focus_blocking_status.dart';
import 'package:lockin/features/focus/domain/focus_session.dart';
import 'package:lockin/features/focus/presentation/focus_screen.dart';
import 'package:lockin/features/focus/presentation/widgets/focus_controls.dart';
import 'package:lockin/features/focus/presentation/widgets/focus_timer_display.dart';

void main() {
  testWidgets(
    'renders idle, running, paused, and completed states in Quiet Ledger',
    (tester) async {
      final now = DateTime.utc(2026, 12, 25, 10, 0);
      await _pumpFocus(tester, clockNow: now, session: null);

      expect(find.byType(LockinPage), findsOneWidget);
      expect(find.byType(LockinPanel), findsNothing);
      expect(find.byType(LockinEyebrow), findsNothing);
      expect(find.text('Start focus'), findsOneWidget);

      await _pumpFocus(
        tester,
        clockNow: now,
        session: FocusSession(
          id: 's1',
          taskTitle: 'Write tests',
          status: FocusSessionStatus.running,
          plannedDurationSeconds: 1500,
          elapsedSeconds: 300,
          startedAt: now.subtract(const Duration(minutes: 5)),
          createdAt: now.subtract(const Duration(minutes: 5)),
        ),
      );
      expect(find.byType(FocusTimerDisplay), findsOneWidget);
      expect(find.text('Focus active'), findsOneWidget);
      expect(find.text('Pause'), findsOneWidget);

      await _pumpFocus(
        tester,
        clockNow: now,
        session: FocusSession(
          id: 's1',
          taskTitle: 'Write tests',
          status: FocusSessionStatus.paused,
          plannedDurationSeconds: 1500,
          elapsedSeconds: 300,
          startedAt: now.subtract(const Duration(minutes: 5)),
          createdAt: now.subtract(const Duration(minutes: 5)),
        ),
      );
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);

      await _pumpFocus(
        tester,
        clockNow: now,
        session: FocusSession(
          id: 's1',
          taskTitle: 'Write tests',
          status: FocusSessionStatus.completed,
          plannedDurationSeconds: 1500,
          elapsedSeconds: 1500,
          startedAt: now.subtract(const Duration(minutes: 25)),
          completedAt: now,
          createdAt: now.subtract(const Duration(minutes: 25)),
        ),
      );
      expect(find.text('Session complete'), findsOneWidget);
      expect(find.text('Start break'), findsOneWidget);
    },
  );

  testWidgets('pause, resume, finish, and cancel controls invoke callbacks', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 25, 10, 0);
    var pauseCalls = 0;
    var resumeCalls = 0;
    var finishCalls = 0;
    var cancelCalls = 0;

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: FocusControls(
            session: FocusSession(
              id: 's1',
              taskTitle: 'Deep work',
              status: FocusSessionStatus.running,
              plannedDurationSeconds: 1500,
              elapsedSeconds: 0,
              startedAt: now,
              createdAt: now,
            ),
            onStart: () {},
            onPause: () => pauseCalls++,
            onResume: () => resumeCalls++,
            onFinish: () => finishCalls++,
            onCancel: () => cancelCalls++,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pause'));
    await tester.tap(find.text('End session'));
    await tester.tap(find.text('Cancel'));
    await tester.pump();

    expect(pauseCalls, 1);
    expect(finishCalls, 1);
    expect(cancelCalls, 1);
    expect(resumeCalls, 0);
  });

  testWidgets('holds at 320px width and 200% text scale without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.utc(2026, 12, 25, 10, 0);
    await _pumpFocus(
      tester,
      clockNow: now,
      textScale: 2.0,
      session: FocusSession(
        id: 's1',
        taskTitle: 'Short screen check',
        status: FocusSessionStatus.running,
        plannedDurationSeconds: 1500,
        elapsedSeconds: 600,
        startedAt: now.subtract(const Duration(minutes: 10)),
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(FocusTimerDisplay), findsOneWidget);
  });

  testWidgets('renders with reduced motion without animation errors', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 25, 10, 0);
    await _pumpFocus(
      tester,
      clockNow: now,
      disableAnimations: true,
      session: FocusSession(
        id: 's1',
        taskTitle: 'Reduced motion',
        status: FocusSessionStatus.running,
        plannedDurationSeconds: 1500,
        elapsedSeconds: 300,
        startedAt: now.subtract(const Duration(minutes: 5)),
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
    );

    final tween = tester.widget<TweenAnimationBuilder<double>>(
      find.byType(TweenAnimationBuilder<double>),
    );
    expect(tween.duration, Duration.zero);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'triggers single haptic per interaction via mocked platform channel',
    (tester) async {
      final hapticsCalls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'HapticFeedback.vibrate') {
              hapticsCalls.add('${call.arguments}');
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      final now = DateTime.utc(2026, 12, 25, 10, 0);
      await _pumpFocus(
        tester,
        clockNow: now,
        session: FocusSession(
          id: 's1',
          taskTitle: 'Haptic check',
          status: FocusSessionStatus.running,
          plannedDurationSeconds: 1500,
          elapsedSeconds: 0,
          startedAt: now,
          createdAt: now,
        ),
      );

      await tester.tap(find.text('Pause'));
      await tester.pump();

      expect(hapticsCalls, hasLength(1));
    },
  );
}

Future<void> _pumpFocus(
  WidgetTester tester, {
  required DateTime clockNow,
  FocusSession? session,
  double textScale = 1.0,
  bool disableAnimations = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  final overrides = <Override>[
    sharedPreferencesProvider.overrideWithValue(prefs),
    clockProvider.overrideWithValue(_TestClock(clockNow)),
    focusControllerProvider.overrideWithBuild(
      (ref, notifier) => FocusControllerState(session: session),
    ),
    focusHistoryProvider.overrideWith((ref) => Stream.value(const [])),
    focusBlockingStatusProvider.overrideWith(
      (ref) => Future.value(
        const FocusBlockingStatus(
          supported: false,
          disclosureAccepted: false,
          accessibilityEnabled: false,
          selectedPackages: <String>{},
          focusBlockingActive: false,
        ),
      ),
    ),
  ];

  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: disableAnimations,
          ),
          child: child!,
        ),
        home: const FocusScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

class _TestClock implements Clock {
  const _TestClock(this._now);
  final DateTime _now;

  @override
  DateTime now() => _now;
}
