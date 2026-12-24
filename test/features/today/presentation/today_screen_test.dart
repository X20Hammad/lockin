// Widget tests for the Quiet Ledger Today workspace.

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lockin/core/data/repositories/drift_completion_repository.dart';
import 'package:lockin/core/database/app_database.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/domain/recurrence.dart';
import 'package:lockin/core/providers/clock_provider.dart';
import 'package:lockin/core/providers/database_providers.dart';
import 'package:lockin/core/providers/shared_preferences_provider.dart';
import 'package:lockin/core/theme/app_theme.dart';
import 'package:lockin/core/theme/lockin_colors.dart';
import 'package:lockin/core/widgets/lockin_components.dart';
import 'package:lockin/core/widgets/lockin_motion.dart';
import 'package:lockin/features/habits/data/drift_habit_repository.dart';
import 'package:lockin/features/habits/domain/habit_item.dart';
import 'package:lockin/features/tasks/data/drift_task_repository.dart';
import 'package:lockin/features/tasks/domain/task_item.dart';
import 'package:lockin/features/today/application/today_providers.dart';
import 'package:lockin/features/today/data/drift_daily_top_three_repository.dart';
import 'package:lockin/features/today/domain/daily_top_three_item.dart';
import 'package:lockin/features/today/presentation/today_screen.dart';

void main() {
  testWidgets(
    'renders header, status, sections, and provider content in both themes',
    (tester) async {
      final env = await _createEnv();
      final write = await env.tasks.create(
        title: 'Write weekly report',
        dueDate: env.today,
      );
      final call = await env.tasks.create(
        title: 'Call the clinic',
        dueDate: env.today,
      );
      await env.tasks.create(
        title: 'Renew insurance',
        dueDate: env.today.addDays(-1),
      );
      final read = await env.habits.create(
        title: 'Read',
        startDate: env.today,
        recurrence: Recurrence.daily(),
      );
      await env.habits.create(
        title: 'Walk',
        startDate: env.today,
        recurrence: Recurrence.daily(),
        targetCount: 2,
      );
      await env.habits.recordCompletion(
        habitId: read.id,
        date: env.today,
        count: 1,
      );
      await env.topThree.addTask(env.today, write.id);
      await env.topThree.addTask(env.today, call.id);

      for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        final colors = theme.extension<LockinColors>()!;
        await _pumpToday(tester, env, theme: theme);

        expect(find.text('TUE, DEC 22'), findsOneWidget);
        expect(find.text('Good morning'), findsOneWidget);
        expect(find.text('One clear next step.'), findsOneWidget);
        final greeting = tester.widget<Text>(find.text('Good morning'));
        expect(greeting.style?.color, colors.ink);
        expect(greeting.style?.fontFamily, 'Newsreader');
        expect(greeting.style?.fontSize, 40);

        expect(find.byType(LockinSectionHeading), findsNWidgets(3));
        expect(find.text('Top 3'), findsOneWidget);
        expect(find.text('Habits'), findsOneWidget);
        expect(find.text('Tasks'), findsOneWidget);
        expect(find.text('Choose tasks'), findsOneWidget);
        expect(find.text('All habits'), findsOneWidget);
        expect(find.text('All tasks'), findsOneWidget);

        expect(find.byType(Card), findsNothing);
        expect(find.byType(LockinPanel), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.textContaining('Level 1'), findsOneWidget);
        expect(find.textContaining('XP'), findsOneWidget);
        expect(find.text('1 of 4 commitments complete'), findsOneWidget);
        expect(find.text('Tasks 0/2  ·  Habits 1/2'), findsOneWidget);

        final bars = tester
            .widgetList<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .toList();
        expect(bars, hasLength(2));
        for (final bar in bars) {
          expect(bar.color, colors.progressFill);
          expect(bar.backgroundColor, colors.progressTrack);
          expect(bar.minHeight, 2);
        }

        expect(find.text('01'), findsOneWidget);
        expect(find.text('02'), findsOneWidget);
        expect(find.text('Write weekly report'), findsNWidgets(2));
        expect(find.text('Call the clinic'), findsNWidgets(2));
        expect(find.text('OVERDUE'), findsOneWidget);
        expect(find.text('DUE TODAY'), findsOneWidget);
        expect(find.text('Renew insurance'), findsOneWidget);
        expect(find.text('Overdue'), findsOneWidget);
        expect(find.text('Read'), findsOneWidget);
        expect(find.text('Walk'), findsOneWidget);
        expect(find.text('1 day streak'), findsNWidgets(2));

        final streak = tester.widget<Text>(find.text('1 day streak').first);
        expect(streak.style?.color, colors.inkSecondary);
        expect(streak.style?.fontFamily, 'Archivo');
        expect(streak.style?.fontSize, 13);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('shows empty states and create navigation actions', (
    tester,
  ) async {
    final env = await _createEnv();
    final router = await _pumpToday(tester, env);

    expect(find.text('No commitments scheduled'), findsOneWidget);
    expect(
      find.text('Pick up to three tasks to focus on today.'),
      findsOneWidget,
    );
    expect(find.text('No habits scheduled today.'), findsOneWidget);
    expect(
      find.text(
        'Nothing is due today. You can add a task whenever you are ready.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(TextButton, 'Create a habit'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Create a task'), findsOneWidget);

    await tester.ensureVisible(
      find.widgetWithText(TextButton, 'Create a habit'),
    );
    await tester.tap(find.widgetWithText(TextButton, 'Create a habit'));
    await tester.pumpAndSettle();
    expect(find.text('New habit destination'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(TextButton, 'Create a task'),
    );
    await tester.tap(find.widgetWithText(TextButton, 'Create a task'));
    await tester.pumpAndSettle();
    expect(find.text('New task destination'), findsOneWidget);
  });

  testWidgets('shows skeleton loading states instead of spinners', (
    tester,
  ) async {
    final env = await _createEnv();
    final tasks = StreamController<List<TaskItem>>();
    final habits = StreamController<List<HabitItem>>();
    final topThree = StreamController<List<DailyTopThreeItem>>();
    addTearDown(() async {
      await tasks.close();
      await habits.close();
      await topThree.close();
    });

    await _pumpToday(
      tester,
      env,
      extraOverrides: [
        todayTaskItemsProvider.overrideWith((ref) => tasks.stream),
        habitsDueTodayProvider.overrideWith((ref) => habits.stream),
        dailyTopThreeProvider.overrideWith((ref) => topThree.stream),
        todayProgressProvider.overrideWith((ref) => const AsyncValue.loading()),
      ],
    );

    expect(find.byType(LockinSkeleton), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Top 3'), findsOneWidget);
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows inline error states and retries failed progress', (
    tester,
  ) async {
    final env = await _createEnv();
    var progressBuilds = 0;
    await _pumpToday(
      tester,
      env,
      extraOverrides: [
        todayTaskItemsProvider.overrideWith(
          (ref) => Stream<List<TaskItem>>.error(StateError('tasks')),
        ),
        habitsDueTodayProvider.overrideWith(
          (ref) => Stream<List<HabitItem>>.error(StateError('habits')),
        ),
        dailyTopThreeProvider.overrideWith(
          (ref) => Stream<List<DailyTopThreeItem>>.error(StateError('top3')),
        ),
        todayProgressProvider.overrideWith((ref) {
          progressBuilds++;
          return AsyncValue<TodayProgress>.error(
            StateError('progress'),
            StackTrace.current,
          );
        }),
      ],
    );

    expect(find.text("Couldn't load this section."), findsOneWidget);
    expect(find.text("Couldn't load the Top 3."), findsOneWidget);
    expect(find.text("Couldn't load habits."), findsOneWidget);
    expect(find.text("Couldn't load tasks."), findsOneWidget);
    expect(
      find.text('Try again. Your data is stored on this device.'),
      findsNWidgets(4),
    );
    expect(find.widgetWithText(TextButton, 'Retry'), findsNWidgets(4));
    expect(find.byIcon(Icons.error_outline), findsNWidgets(4));
    expect(find.byType(LockinSkeleton), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          calls.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final before = progressBuilds;
    await tester.tap(find.widgetWithText(TextButton, 'Retry').first);
    await tester.pumpAndSettle();
    expect(progressBuilds, greaterThan(before));
    expect(calls, ['HapticFeedbackType.selectionClick']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('completes tasks and habits through real repositories', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final env = await _createEnv();
    final task = await env.tasks.create(
      title: 'Write report',
      dueDate: env.today,
    );
    final habit = await env.habits.create(
      title: 'Walk',
      startDate: env.today,
      recurrence: Recurrence.daily(),
      targetCount: 2,
    );
    await env.topThree.addTask(env.today, task.id);
    final colors = AppTheme.lightTheme.extension<LockinColors>()!;
    await _pumpToday(tester, env);

    final checkboxes = find.byType(Checkbox);
    expect(checkboxes, findsNWidgets(2));
    expect(find.bySemanticsLabel('Complete Write report'), findsNWidgets(2));

    // The Tasks row checkbox toggles the task through the real repository.
    await _tapVisible(tester, checkboxes.last);
    var storedTask = await env.tasks.getById(task.id);
    expect(storedTask?.isCompleted, isTrue);
    expect(find.bySemanticsLabel('Mark Write report open'), findsNWidgets(2));
    final completedTitle = tester.widget<Text>(find.text('Write report').last);
    expect(completedTitle.style?.decoration, TextDecoration.lineThrough);
    expect(completedTitle.style?.color, colors.inkSecondary);

    await _tapVisible(tester, checkboxes.first);
    storedTask = await env.tasks.getById(task.id);
    expect(storedTask?.isCompleted, isFalse);

    expect(find.text('0 of 2'), findsOneWidget);
    expect(find.text('0 / 2'), findsOneWidget);
    final increase = find.widgetWithIcon(IconButton, Icons.add);
    await _tapVisible(tester, increase);
    expect((await env.habits.getById(habit.id))?.countOn(env.today), 1);
    expect(find.text('1 of 2'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.tap(increase);
    await tester.pumpAndSettle();
    expect((await env.habits.getById(habit.id))?.countOn(env.today), 2);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    final completedCount = tester.widget<Text>(find.text('2 / 2'));
    expect(completedCount.style?.color, colors.success);
    expect(find.text('1 of 2 commitments complete'), findsOneWidget);

    await tester.tap(find.widgetWithIcon(IconButton, Icons.remove));
    await tester.pumpAndSettle();
    expect((await env.habits.getById(habit.id))?.countOn(env.today), 1);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNothing);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets('reorders, removes, and adds today Top 3 selections', (
    tester,
  ) async {
    final env = await _createEnv();
    final alpha = await env.tasks.create(
      title: 'Alpha task',
      dueDate: env.today,
    );
    final beta = await env.tasks.create(title: 'Beta task', dueDate: env.today);
    final gamma = await env.tasks.create(
      title: 'Gamma task',
      dueDate: env.today,
    );
    await env.topThree.addTask(env.today, alpha.id);
    await env.topThree.addTask(env.today, beta.id);
    await _pumpToday(tester, env);

    expect(find.text('01'), findsOneWidget);
    expect(find.text('02'), findsOneWidget);

    await _tapVisible(
      tester,
      find.widgetWithIcon(IconButton, Icons.arrow_downward).first,
    );
    var selections = await env.topThree.getForDate(env.today);
    expect(selections.map((item) => item.commitmentId), [beta.id, alpha.id]);
    expect(selections.map((item) => item.position), [1, 2]);

    await _tapVisible(
      tester,
      find.widgetWithIcon(IconButton, Icons.arrow_upward).last,
    );
    selections = await env.topThree.getForDate(env.today);
    expect(selections.map((item) => item.commitmentId), [alpha.id, beta.id]);

    await _tapVisible(
      tester,
      find.widgetWithIcon(IconButton, Icons.close).first,
    );
    selections = await env.topThree.getForDate(env.today);
    expect(selections.map((item) => item.commitmentId), [beta.id]);
    expect(find.text('Alpha task'), findsOneWidget);

    await _tapVisible(tester, find.text('Choose tasks'));
    expect(find.text('Choose a task'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Beta task'), findsNothing);
    await tester.tap(find.widgetWithText(InkWell, 'Gamma task'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a task'), findsNothing);
    selections = await env.topThree.getForDate(env.today);
    expect(selections.map((item) => item.commitmentId), [beta.id, gamma.id]);

    await _tapVisible(tester, find.text('Choose tasks'));
    await tester.tap(find.widgetWithText(InkWell, 'Alpha task'));
    await tester.pumpAndSettle();
    selections = await env.topThree.getForDate(env.today);
    expect(selections, hasLength(3));

    await _tapVisible(tester, find.text('Choose tasks'));
    expect(find.text('No other active tasks available.'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Choose a task'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Top 3 picker reports errors and retries the task feed', (
    tester,
  ) async {
    final env = await _createEnv();
    var attempts = 0;
    await _pumpToday(
      tester,
      env,
      extraOverrides: [
        allActiveTaskItemsProvider.overrideWith((ref) {
          attempts++;
          return Stream<List<TaskItem>>.error(StateError('task feed'));
        }),
      ],
    );

    await tester.tap(find.text('Choose tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a task'), findsOneWidget);
    expect(find.text('Tasks are unavailable.'), findsOneWidget);
    expect(
      find.text('Try again. Your data is stored on this device.'),
      findsOneWidget,
    );
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          calls.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final before = attempts;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(attempts, greaterThan(before));
    expect(calls, ['HapticFeedbackType.selectionClick']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigates to focus, tasks, habits, and habit detail routes', (
    tester,
  ) async {
    final env = await _createEnv();
    final habit = await env.habits.create(
      title: 'Read',
      startDate: env.today,
      recurrence: Recurrence.daily(),
    );
    final router = await _pumpToday(tester, env);

    await tester.tap(find.byTooltip('Start focus session'));
    await tester.pumpAndSettle();
    expect(find.text('Focus destination'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open all tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Tasks destination'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('All habits'));
    await tester.tap(find.text('All habits'));
    await tester.pumpAndSettle();
    expect(find.text('Habits destination'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('All tasks'));
    await tester.tap(find.text('All tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Tasks destination'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Read'));
    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();
    expect(find.text('Habit ${habit.id}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits 320px at 200% text and caps reading width on expanded', (
    tester,
  ) async {
    final env = await _createEnv();
    final task = await env.tasks.create(
      title: 'Review the quarterly budget and call the clinic before noon',
      dueDate: env.today,
    );
    await env.tasks.create(
      title: 'Renew the insurance policy before the deadline',
      dueDate: env.today.addDays(-1),
    );
    await env.habits.create(
      title: 'Read twenty pages of the design book',
      startDate: env.today,
      recurrence: Recurrence.daily(),
      targetCount: 2,
    );
    await env.topThree.addTask(env.today, task.id);

    await _pumpToday(tester, env, size: const Size(320, 640), textScale: 2);

    expect(tester.takeException(), isNull);
    expect(find.text('Good morning'), findsOneWidget);
    expect(find.byType(LockinSectionHeading), findsNWidgets(3));
    expect(tester.getSize(find.byType(Checkbox).first).width, 48);
    expect(tester.getSize(find.byType(Checkbox).first).height, 48);
    final focusButton = find.ancestor(
      of: find.byIcon(Icons.center_focus_strong),
      matching: find.byType(IconButton),
    );
    final focusSize = tester.getSize(focusButton);
    expect(focusSize.width, greaterThanOrEqualTo(48));
    expect(focusSize.height, greaterThanOrEqualTo(48));
    final stepButton = find.ancestor(
      of: find.byIcon(Icons.add),
      matching: find.byType(IconButton),
    );
    final stepSize = tester.getSize(stepButton);
    expect(stepSize.width, greaterThanOrEqualTo(48));
    expect(stepSize.height, greaterThanOrEqualTo(48));

    await _pumpToday(tester, env, size: const Size(1024, 800));
    final constrained = tester.widget<ConstrainedBox>(
      find.byKey(const ValueKey<String>('lockin_page_content')),
    );
    expect(constrained.constraints.maxWidth, 720);
    expect(tester.takeException(), isNull);
  });

  testWidgets('emits single haptics for Today interactions', (tester) async {
    final env = await _createEnv();
    final alpha = await env.tasks.create(
      title: 'Alpha task',
      dueDate: env.today,
    );
    final beta = await env.tasks.create(title: 'Beta task', dueDate: env.today);
    final habit = await env.habits.create(
      title: 'Walk',
      startDate: env.today,
      recurrence: Recurrence.daily(),
      targetCount: 2,
    );
    await env.topThree.addTask(env.today, alpha.id);
    await env.topThree.addTask(env.today, beta.id);
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          calls.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pumpToday(tester, env);
    expect(calls, isEmpty);

    await _tapVisible(tester, find.byType(Checkbox).first);
    expect(calls, ['HapticFeedbackType.mediumImpact']);
    await _tapVisible(tester, find.byType(Checkbox).first);
    expect(calls.last, 'HapticFeedbackType.selectionClick');
    expect(calls, hasLength(2));

    await _tapVisible(
      tester,
      find.widgetWithIcon(IconButton, Icons.arrow_downward).first,
    );
    expect(calls, hasLength(3));
    expect(calls.last, 'HapticFeedbackType.selectionClick');
    await _tapVisible(
      tester,
      find.widgetWithIcon(IconButton, Icons.arrow_downward).last,
    );
    expect(calls, hasLength(3));

    await _tapVisible(
      tester,
      find.widgetWithIcon(IconButton, Icons.close).first,
    );
    expect(calls, hasLength(4));
    expect(calls.last, 'HapticFeedbackType.selectionClick');

    await _tapVisible(tester, find.byType(Checkbox).last);
    expect(calls, hasLength(5));
    expect(calls.last, 'HapticFeedbackType.mediumImpact');

    final increase = find.widgetWithIcon(IconButton, Icons.add);
    await _tapVisible(tester, increase);
    expect(calls, hasLength(6));
    expect(calls.last, 'HapticFeedbackType.selectionClick');
    await tester.tap(increase);
    await tester.pumpAndSettle();
    expect(calls, hasLength(7));
    expect(calls.last, 'HapticFeedbackType.mediumImpact');
    expect((await env.habits.getById(habit.id))?.countOn(env.today), 2);

    await _tapVisible(tester, find.text('Choose tasks'));
    expect(calls, hasLength(8));
    expect(calls.last, 'HapticFeedbackType.lightImpact');
    await tester.tap(find.widgetWithText(InkWell, 'Beta task'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(9));
    expect(calls.last, 'HapticFeedbackType.selectionClick');

    await tester.tap(find.byTooltip('Start focus session'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(10));
    expect(calls.last, 'HapticFeedbackType.lightImpact');
    expect(find.text('Focus destination'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('suppresses haptics when the preference is disabled', (
    tester,
  ) async {
    final env = await _createEnv();
    final task = await env.tasks.create(
      title: 'Alpha task',
      dueDate: env.today,
    );
    await env.habits.create(
      title: 'Walk',
      startDate: env.today,
      recurrence: Recurrence.daily(),
    );
    await env.topThree.addTask(env.today, task.id);
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          calls.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await _pumpToday(tester, env, hapticsEnabled: false);

    await _tapVisible(tester, find.byType(Checkbox).first);
    await _tapVisible(tester, find.widgetWithIcon(IconButton, Icons.add));
    await _tapVisible(tester, find.text('Choose tasks'));
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

class _Env {
  _Env({
    required this.database,
    required this.clock,
    required this.tasks,
    required this.habits,
    required this.topThree,
  });

  final AppDatabase database;
  final _FixedClock clock;
  final DriftTaskRepository tasks;
  final DriftHabitRepository habits;
  final DriftDailyTopThreeRepository topThree;
  final CalendarDate today = CalendarDate(2026, 12, 22);
}

Future<_Env> _createEnv() async {
  final database = AppDatabase.forExecutor(NativeDatabase.memory());
  await database.customSelect('SELECT 1').get();
  addTearDown(database.close);
  final clock = _FixedClock(DateTime(2026, 12, 22, 9));
  final completions = DriftCompletionRepository(database, clock);
  return _Env(
    database: database,
    clock: clock,
    tasks: DriftTaskRepository(database, clock),
    habits: DriftHabitRepository(database, clock, completions),
    topThree: DriftDailyTopThreeRepository(database),
  );
}

Future<GoRouter> _pumpToday(
  WidgetTester tester,
  _Env env, {
  ThemeData? theme,
  Size size = const Size(400, 800),
  double textScale = 1,
  bool hapticsEnabled = true,
  List<Override> extraOverrides = const [],
}) async {
  SharedPreferences.setMockInitialValues({
    'lockin_haptics_enabled': hapticsEnabled,
  });
  final preferences = await SharedPreferences.getInstance();
  await tester.binding.setSurfaceSize(size);
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const TodayScreen()),
      GoRoute(
        path: '/focus',
        builder: (context, state) => const _Destination('Focus destination'),
      ),
      GoRoute(
        path: '/tasks',
        builder: (context, state) => const _Destination('Tasks destination'),
      ),
      GoRoute(
        path: '/tasks/new',
        builder: (context, state) => const _Destination('New task destination'),
      ),
      GoRoute(
        path: '/habits',
        builder: (context, state) => const _Destination('Habits destination'),
      ),
      GoRoute(
        path: '/habits/new',
        builder: (context, state) =>
            const _Destination('New habit destination'),
      ),
      GoRoute(
        path: '/habits/:id',
        builder: (context, state) =>
            _Destination('Habit ${state.pathParameters['id']}'),
      ),
    ],
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    router.dispose();
    await tester.binding.setSurfaceSize(null);
  });
  await tester.pumpWidget(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        appDatabaseProvider.overrideWithValue(env.database),
        clockProvider.overrideWithValue(env.clock),
        sharedPreferencesProvider.overrideWithValue(preferences),
        ...extraOverrides,
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp.router(
          theme: theme ?? AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          themeAnimationDuration: Duration.zero,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

class _Destination extends StatelessWidget {
  const _Destination(this.label);

  final String label;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(label)));
}

class _FixedClock implements Clock {
  const _FixedClock(this.instant);

  final DateTime instant;

  @override
  DateTime now() => instant;
}
