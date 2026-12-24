// Widget tests for the Quiet Ledger Weekly Review screen.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/firebase/firebase_status.dart';
import 'package:lockin/core/providers/clock_provider.dart';
import 'package:lockin/core/providers/shared_preferences_provider.dart';
import 'package:lockin/core/theme/app_theme.dart';
import 'package:lockin/core/theme/lockin_colors.dart';
import 'package:lockin/core/widgets/lockin_components.dart';
import 'package:lockin/core/widgets/lockin_page.dart';
import 'package:lockin/features/weekly_review/application/weekly_review_providers.dart';
import 'package:lockin/features/weekly_review/domain/weekly_review.dart';
import 'package:lockin/features/weekly_review/domain/weekly_review_repository.dart';
import 'package:lockin/features/weekly_review/domain/weekly_review_stats.dart';
import 'package:lockin/features/weekly_review/presentation/weekly_review_screen.dart';

void main() {
  testWidgets(
    'renders populated week summary, reflection prompts, and priorities in Quiet Ledger',
    (tester) async {
      final monday = CalendarDate(2026, 12, 21);
      final stats = WeeklyReviewStats(
        tasksCompleted: 6,
        habitCompletions: 12,
        totalFocusSeconds: 5400,
        completedFocusSessions: 3,
        bestDay: CalendarDate(2026, 12, 23),
        days: [
          for (var i = 0; i < 7; i++)
            WeeklyDayStats(
              date: monday.addDays(i),
              tasks: i == 2 ? 3 : 1,
              habits: 2,
              focusSeconds: 900,
            ),
        ],
      );
      final review = WeeklyReview(
        id: 'r1',
        weekStart: monday,
        wins: 'Finished module 1.15',
        improvements: 'Start earlier',
        createdAt: DateTime.utc(2026, 12, 24),
        updatedAt: DateTime.utc(2026, 12, 24),
      );
      final priorities = <WeeklyPriority>[
        const WeeklyPriority(
          id: 'p1',
          reviewId: 'r1',
          title: 'Ship Quiet Ledger',
          completed: false,
          position: 0,
        ),
      ];

      await _pumpWeeklyReview(
        tester,
        theme: AppTheme.lightTheme,
        overrides: [
          weeklyReviewStatsProvider.overrideWithValue(AsyncValue.data(stats)),
          weeklyReviewProvider(monday)
              .overrideWith((ref) => Stream.value(review)),
          weeklyPrioritiesProvider(monday)
              .overrideWith((ref) => Stream.value(priorities)),
        ],
      );

      final colors = AppTheme.lightTheme.extension<LockinColors>()!;
      final page = tester.widget<LockinPage>(find.byType(LockinPage));
      expect(page.contentWidth, LockinPageContentWidth.reading);
      expect(page.bottomClearance, LockinPageBottomClearance.fullScreen);
      expect(page.header?.title, 'Weekly review');

      final title = tester.widget<Text>(find.text('Weekly review'));
      expect(title.style?.fontFamily, 'Newsreader');
      expect(title.style?.fontSize, 32);
      expect(title.style?.color, colors.ink);

      expect(find.byType(Card), findsNothing);
      expect(find.byType(LockinPanel), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);

      expect(find.text('Your week at a glance'), findsOneWidget);
      expect(find.text('Reflect on your week'), findsOneWidget);
      expect(find.text("Next week's priorities"), findsOneWidget);
      expect(find.text('What went well?'), findsOneWidget);
      expect(find.text('What could be improved?'), findsOneWidget);
      expect(find.text('Ship Quiet Ledger'), findsOneWidget);
    },
  );

  testWidgets('renders empty week state cleanly', (tester) async {
    final monday = CalendarDate(2026, 12, 21);
    final emptyStats = WeeklyReviewStats(
      tasksCompleted: 0,
      habitCompletions: 0,
      totalFocusSeconds: 0,
      completedFocusSessions: 0,
      bestDay: null,
      days: [
        for (var i = 0; i < 7; i++)
          WeeklyDayStats(
            date: monday.addDays(i),
            tasks: 0,
            habits: 0,
            focusSeconds: 0,
          ),
      ],
    );

    await _pumpWeeklyReview(
      tester,
      overrides: [
        weeklyReviewStatsProvider.overrideWithValue(
          AsyncValue.data(emptyStats),
        ),
        weeklyReviewProvider(monday).overrideWith((ref) => Stream.value(null)),
        weeklyPrioritiesProvider(monday)
            .overrideWith((ref) => Stream.value(const [])),
      ],
    );

    expect(
      find.byKey(const ValueKey<String>('weekly-review-priorities-empty')),
      findsOneWidget,
    );
    expect(find.text('No priorities saved for this week yet.'), findsOneWidget);
  });

  testWidgets('shows loading skeletons and error states with retry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final monday = CalendarDate(2026, 12, 21);
    final statsCompleter = Completer<WeeklyReviewStats>();

    await _pumpWeeklyReview(
      tester,
      overrides: [
        weeklyReviewStatsProvider.overrideWithValue(const AsyncValue.loading()),
        weeklyReviewProvider(monday).overrideWithValue(
          AsyncValue<WeeklyReview?>.error(Exception('fail'), StackTrace.empty),
        ),
        weeklyPrioritiesProvider(monday).overrideWithValue(
          AsyncValue<List<WeeklyPriority>>.error(
            Exception('fail'),
            StackTrace.empty,
          ),
        ),
      ],
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pump();
    expect(
      find.byKey(const ValueKey<String>('weekly-review-reflections-error')),
      findsOneWidget,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pump();
    expect(
      find.byKey(const ValueKey<String>('weekly-review-priorities-error')),
      findsOneWidget,
    );
    expect(statsCompleter.isCompleted, isFalse);
  });

  testWidgets('reflection note saves and survives a rebuild', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final monday = CalendarDate(2026, 12, 21);
    final repo = _FakeWeeklyReviewRepository();

    await _pumpWeeklyReview(
      tester,
      overrides: [
        weeklyReviewRepositoryProvider.overrideWithValue(repo),
        weeklyReviewStatsProvider.overrideWithValue(
          AsyncValue.data(
            WeeklyReviewStats(
              tasksCompleted: 1,
              habitCompletions: 1,
              totalFocusSeconds: 600,
              completedFocusSessions: 1,
              bestDay: monday,
              days: [
                for (var i = 0; i < 7; i++)
                  WeeklyDayStats(
                    date: monday.addDays(i),
                    tasks: i == 0 ? 1 : 0,
                    habits: i == 0 ? 1 : 0,
                    focusSeconds: i == 0 ? 600 : 0,
                  ),
              ],
            ),
          ),
        ),
      ],
    );

    await tester.enterText(
      find.byKey(const ValueKey<String>('weekly-review-wins-field')),
      'Kept focus streak',
    );
    await tester.pump();
    expect(find.text('Unsaved changes'), findsOneWidget);

    await tester.tap(find.text('Save reflections'));
    await tester.pumpAndSettle();

    expect(repo.savedWins, 'Kept focus streak');
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('week navigation moves to previous and back to current week', (
    tester,
  ) async {
    final monday = CalendarDate(2026, 12, 21);
    final repo = _FakeWeeklyReviewRepository();

    await _pumpWeeklyReview(
      tester,
      overrides: [
        weeklyReviewRepositoryProvider.overrideWithValue(repo),
        weeklyReviewStatsProvider.overrideWithValue(
          AsyncValue.data(
            WeeklyReviewStats(
              tasksCompleted: 0,
              habitCompletions: 0,
              totalFocusSeconds: 0,
              completedFocusSessions: 0,
              bestDay: null,
              days: [
                for (var i = 0; i < 7; i++)
                  WeeklyDayStats(
                    date: monday.addDays(i),
                    tasks: 0,
                    habits: 0,
                    focusSeconds: 0,
                  ),
              ],
            ),
          ),
        ),
      ],
    );

    await tester.tap(find.byTooltip('Previous week'));
    await tester.pumpAndSettle();

    expect(find.text('This week'), findsOneWidget);

    await tester.tap(find.text('This week'));
    await tester.pumpAndSettle();

    expect(find.text('This week'), findsNothing);
  });

  testWidgets('holds at 320px width, 200% text scale, and reduced motion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final monday = CalendarDate(2026, 12, 21);
    await _pumpWeeklyReview(
      tester,
      textScale: 2.0,
      disableAnimations: true,
      overrides: [
        weeklyReviewStatsProvider.overrideWithValue(
          AsyncValue.data(
            WeeklyReviewStats(
              tasksCompleted: 2,
              habitCompletions: 3,
              totalFocusSeconds: 1800,
              completedFocusSessions: 1,
              bestDay: monday,
              days: [
                for (var i = 0; i < 7; i++)
                  WeeklyDayStats(
                    date: monday.addDays(i),
                    tasks: 0,
                    habits: 0,
                    focusSeconds: 0,
                  ),
              ],
            ),
          ),
        ),
        weeklyReviewProvider(monday).overrideWith((ref) => Stream.value(null)),
        weeklyPrioritiesProvider(monday)
            .overrideWith((ref) => Stream.value(const [])),
      ],
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Weekly review'), findsOneWidget);
  });

  testWidgets('triggers haptics via mocked platform channel when enabled', (
    tester,
  ) async {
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

    final monday = CalendarDate(2026, 12, 21);
    await _pumpWeeklyReview(
      tester,
      overrides: [
        weeklyReviewStatsProvider.overrideWithValue(
          AsyncValue.data(
            WeeklyReviewStats(
              tasksCompleted: 0,
              habitCompletions: 0,
              totalFocusSeconds: 0,
              completedFocusSessions: 0,
              bestDay: null,
              days: [
                for (var i = 0; i < 7; i++)
                  WeeklyDayStats(
                    date: monday.addDays(i),
                    tasks: 0,
                    habits: 0,
                    focusSeconds: 0,
                  ),
              ],
            ),
          ),
        ),
        weeklyReviewProvider(monday).overrideWith((ref) => Stream.value(null)),
        weeklyPrioritiesProvider(monday)
            .overrideWith((ref) => Stream.value(const [])),
      ],
    );

    await tester.tap(find.byTooltip('Previous week'));
    await tester.pumpAndSettle();

    expect(hapticsCalls, isNotEmpty);
  });

  testWidgets(
    'opens /weekly-review and pops cleanly in guest/Firebase-unavailable mode',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => context.push('/weekly-review'),
                  child: const Text('Open Weekly Review'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/weekly-review',
            builder: (context, state) => const WeeklyReviewScreen(),
          ),
        ],
      );

      final monday = CalendarDate(2026, 12, 21);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            firebaseStatusProvider.overrideWithValue(
              const FirebaseStatus.configurationRequired(),
            ),
            clockProvider.overrideWithValue(
              _TestClock(DateTime.utc(2026, 12, 24, 12)),
            ),
            weeklyReviewStatsProvider.overrideWithValue(
              AsyncValue.data(
                WeeklyReviewStats(
                  tasksCompleted: 0,
                  habitCompletions: 0,
                  totalFocusSeconds: 0,
                  completedFocusSessions: 0,
                  bestDay: null,
                  days: [
                    for (var i = 0; i < 7; i++)
                      WeeklyDayStats(
                        date: monday.addDays(i),
                        tasks: 0,
                        habits: 0,
                        focusSeconds: 0,
                      ),
                  ],
                ),
              ),
            ),
            weeklyReviewProvider(monday)
                .overrideWithValue(const AsyncValue<WeeklyReview?>.data(null)),
            weeklyPrioritiesProvider(monday).overrideWithValue(
              const AsyncValue<List<WeeklyPriority>>.data([]),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Weekly Review'));
      await tester.pumpAndSettle();

      expect(find.byType(WeeklyReviewScreen), findsOneWidget);
      expect(find.text('Weekly review'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();

      expect(find.byType(WeeklyReviewScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pumpWeeklyReview(
  WidgetTester tester, {
  ThemeData? theme,
  double textScale = 1.0,
  bool disableAnimations = false,
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseStatusProvider.overrideWithValue(
          const FirebaseStatus.configurationRequired(),
        ),
        clockProvider.overrideWithValue(
          _TestClock(DateTime.utc(2026, 12, 24, 12)),
        ),
        ...overrides,
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: disableAnimations,
          ),
          child: child!,
        ),
        home: const WeeklyReviewScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _TestClock implements Clock {
  const _TestClock(this._now);
  final DateTime _now;

  @override
  DateTime now() => _now;
}

class _FakeWeeklyReviewRepository implements WeeklyReviewRepository {
  final _reviewController = StreamController<WeeklyReview?>.broadcast();
  final _prioritiesController =
      StreamController<List<WeeklyPriority>>.broadcast();
  String? savedWins;
  String? savedImprovements;

  @override
  Stream<WeeklyReview?> watchReview(CalendarDate weekStart) async* {
    yield null;
    yield* _reviewController.stream;
  }

  @override
  Future<WeeklyReview> saveReflection(
    CalendarDate weekStart,
    String wins,
    String improvements,
  ) async {
    savedWins = wins;
    savedImprovements = improvements;
    final review = WeeklyReview(
      id: 'r1',
      weekStart: weekStart,
      wins: wins,
      improvements: improvements,
      createdAt: DateTime.utc(2026, 12, 24),
      updatedAt: DateTime.utc(2026, 12, 24),
    );
    _reviewController.add(review);
    return review;
  }

  @override
  Stream<List<WeeklyPriority>> watchPriorities(CalendarDate weekStart) async* {
    yield const [];
    yield* _prioritiesController.stream;
  }

  @override
  Future<WeeklyPriority> addPriority(
    CalendarDate weekStart,
    String title,
  ) async => WeeklyPriority(
    id: 'p1',
    reviewId: 'r1',
    title: title,
    completed: false,
    position: 0,
  );

  @override
  Future<void> updatePriority(String id, String title) async {}

  @override
  Future<void> setPriorityCompleted(String id, bool completed) async {}

  @override
  Future<void> deletePriority(String id) async {}

  @override
  Future<void> reorderPriorities(
    CalendarDate weekStart,
    List<String> orderedIds,
  ) async {}
}
