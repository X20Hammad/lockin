// Widget tests for the Quiet Ledger Habits list, rows, and create/edit form.

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lockin/core/data/repositories/drift_category_repository.dart';
import 'package:lockin/core/data/repositories/drift_completion_repository.dart';
import 'package:lockin/core/database/app_database.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/category.dart';
import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/domain/commitment.dart';
import 'package:lockin/core/domain/enums.dart';
import 'package:lockin/core/domain/recurrence.dart';
import 'package:lockin/core/providers/clock_provider.dart';
import 'package:lockin/core/providers/database_providers.dart';
import 'package:lockin/core/providers/shared_preferences_provider.dart';
import 'package:lockin/core/theme/app_theme.dart';
import 'package:lockin/core/theme/lockin_colors.dart';
import 'package:lockin/core/widgets/lockin_motion.dart';
import 'package:lockin/features/habits/application/habits_providers.dart';
import 'package:lockin/features/habits/data/drift_habit_repository.dart';
import 'package:lockin/features/habits/domain/habit_item.dart';
import 'package:lockin/features/habits/domain/habit_query.dart';
import 'package:lockin/features/habits/domain/habit_repository.dart';
import 'package:lockin/features/habits/presentation/habit_form_screen.dart';
import 'package:lockin/features/habits/presentation/habits_screen.dart';
import 'package:lockin/features/habits/presentation/widgets/habit_tile.dart';
import 'package:lockin/features/reminders/application/reminder_providers.dart';
import 'package:lockin/features/reminders/domain/reminder.dart';
import 'package:lockin/features/reminders/domain/reminder_repository.dart';

void main() {
  testWidgets(
    'renders header, filter lane, consistency rule, and rows in both themes',
    (tester) async {
      final env = await _createEnv();
      final work = await env.createCategory('Work');
      final read = await env.habits.create(
        title: 'Read',
        startDate: env.today,
        recurrence: Recurrence.daily(),
      );
      await env.habits.recordCompletion(
        habitId: read.id,
        date: env.today,
        count: 1,
      );
      final walk = await env.habits.create(
        title: 'Walk',
        startDate: env.today,
        recurrence: Recurrence.daily(),
        targetCount: 2,
        categoryId: work.id,
      );
      await env.habits.recordCompletion(
        habitId: walk.id,
        date: env.today,
        count: 1,
      );

      for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        final colors = theme.extension<LockinColors>()!;
        await _pumpHabits(tester, env, theme: theme);

        final pageTitle = tester.widget<Text>(find.text('Habits'));
        expect(pageTitle.style?.color, colors.ink);
        expect(pageTitle.style?.fontFamily, 'Newsreader');
        expect(pageTitle.style?.fontSize, 32);
        expect(find.text('Consistency system'), findsNothing);
        expect(find.byType(Card), findsNothing);
        expect(find.byType(FloatingActionButton), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byType(TweenAnimationBuilder<double>), findsNothing);

        expect(
          find.byKey(const ValueKey<String>('habit-filter-all')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('habit-filter-dueToday')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('habit-filter-completedToday')),
          findsOneWidget,
        );
        final allChip = tester.widget<ChoiceChip>(
          find.byKey(const ValueKey<String>('habit-filter-all')),
        );
        expect(allChip.selected, isTrue);
        expect(allChip.selectedColor, colors.ink);

        final summaryLabel = tester.widget<Text>(
          find.text('Today’s consistency'),
        );
        expect(summaryLabel.style?.color, colors.inkSecondary);
        expect(summaryLabel.style?.fontSize, 13);
        expect(summaryLabel.style?.fontFamily, 'Archivo');
        final summaryValue = tester.widget<Text>(
          find.byKey(const ValueKey<String>('habits-consistency-value')),
        );
        expect(summaryValue.data, '1 / 2');
        expect(summaryValue.style?.color, colors.ink);
        expect(summaryValue.style?.fontSize, 12);
        final rule = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(rule.minHeight, 2);
        expect(rule.color, colors.progressFill);
        expect(rule.backgroundColor, colors.surfaceMuted);
        expect(rule.value, 0.5);

        final readRow = _rowFor('Read');
        final walkRow = _rowFor('Walk');
        expect(tester.getSize(readRow).height, greaterThanOrEqualTo(72));
        expect(
          find.descendant(of: readRow, matching: find.byType(Card)),
          findsNothing,
        );
        expect(
          find.descendant(of: readRow, matching: find.byType(Chip)),
          findsNothing,
        );

        final rowTitle = tester.widget<Text>(
          find.descendant(of: readRow, matching: find.text('Read')),
        );
        expect(rowTitle.style?.color, colors.ink);
        expect(rowTitle.style?.fontFamily, 'Archivo');
        expect(rowTitle.style?.fontSize, 16);

        final schedule = tester.widget<Text>(
          find.descendant(of: readRow, matching: find.text('Every day')),
        );
        expect(schedule.style?.color, colors.inkSecondary);
        expect(schedule.style?.fontSize, 13);
        expect(
          find.descendant(of: readRow, matching: find.text('1 day streak')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: readRow,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics &&
                  widget.properties.label == 'Current streak: 1',
            ),
          ),
          findsOneWidget,
        );

        expect(
          find.descendant(of: walkRow, matching: find.text('Every day')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: walkRow, matching: find.text('1 of 2')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: walkRow, matching: find.text('Work')),
          findsOneWidget,
        );
        final categoryDot = tester.widget<Container>(
          find.descendant(
            of: walkRow,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Container &&
                  widget.decoration is BoxDecoration &&
                  (widget.decoration! as BoxDecoration).shape ==
                      BoxShape.circle,
            ),
          ),
        );
        expect(categoryDot.constraints?.maxWidth, 6);
        expect(categoryDot.constraints?.maxHeight, 6);

        final divider = tester.widget<Divider>(
          find.descendant(of: readRow, matching: find.byType(Divider)),
        );
        expect(divider.color, colors.border);
        expect(divider.height, 1);
        expect(divider.indent ?? 0, 0);

        final stepperButtons = find.descendant(
          of: walkRow,
          matching: find.byType(IconButton),
        );
        expect(stepperButtons, findsNWidgets(2));
        final minusSize = tester.getSize(stepperButtons.first);
        final plusSize = tester.getSize(stepperButtons.last);
        expect(minusSize.width, greaterThanOrEqualTo(48));
        expect(minusSize.height, greaterThanOrEqualTo(48));
        expect(plusSize.width, greaterThanOrEqualTo(48));
        expect(plusSize.height, greaterThanOrEqualTo(48));
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('filters by due today and completed today', (tester) async {
    final env = await _createEnv();
    final read = await env.habits.create(
      title: 'Read',
      startDate: env.today,
      recurrence: Recurrence.daily(),
    );
    await env.habits.recordCompletion(
      habitId: read.id,
      date: env.today,
      count: 1,
    );
    env.clock.advance(const Duration(minutes: 1));
    await env.habits.create(
      title: 'Walk',
      startDate: env.today,
      recurrence: Recurrence.daily(),
    );
    env.clock.advance(const Duration(minutes: 1));
    await env.habits.create(
      title: 'Weekend',
      startDate: env.today,
      recurrence: Recurrence.onWeekdays({6, 7}),
    );

    await _pumpHabits(tester, env);
    final consistency = find.byKey(
      const ValueKey<String>('habits-consistency-value'),
    );
    expect(tester.widget<Text>(consistency).data, '1 / 2');
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Walk'), findsOneWidget);
    expect(find.text('Weekend'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('habit-filter-dueToday')),
    );
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Walk'), findsOneWidget);
    expect(find.text('Weekend'), findsNothing);
    expect(tester.widget<Text>(consistency).data, '1 / 2');

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('habit-filter-completedToday')),
    );
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Walk'), findsNothing);
    expect(find.text('Weekend'), findsNothing);
    expect(tester.widget<Text>(consistency).data, '1 / 1');

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('habit-filter-all')),
    );
    expect(find.text('Weekend'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'steps and completes habits and opens details with single haptics',
    (tester) async {
      final env = await _createEnv();
      final walk = await env.habits.create(
        title: 'Walk',
        startDate: env.today,
        recurrence: Recurrence.daily(),
        targetCount: 2,
      );
      final calls = _recordHaptics(tester);
      await _pumpHabits(tester, env);
      expect(calls, isEmpty);

      final row = _rowFor('Walk');
      final plus = find.descendant(
        of: row,
        matching: find.byTooltip('Increase completion count'),
      );
      final minus = find.descendant(
        of: row,
        matching: find.byTooltip('Decrease completion count'),
      );
      expect(calls, isEmpty);

      await _tapVisible(tester, plus);
      expect(calls, ['HapticFeedbackType.selectionClick']);
      expect(await env.habits.getById(walk.id), isNotNull);
      final afterOne = await env.habits.getById(walk.id);
      expect(afterOne?.countOn(env.today), 1);
      expect(find.text('1 of 2'), findsOneWidget);
      expect(find.text('1 / 2'), findsWidgets);

      await _tapVisible(tester, plus);
      expect(calls, [
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.mediumImpact',
      ]);
      final afterTwo = await env.habits.getById(walk.id);
      expect(afterTwo?.countOn(env.today), 2);
      expect(afterTwo?.isCompletedOn(env.today), isTrue);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );

      await _tapVisible(tester, minus);
      expect(calls, [
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.mediumImpact',
        'HapticFeedbackType.selectionClick',
      ]);
      final afterMinus = await env.habits.getById(walk.id);
      expect(afterMinus?.countOn(env.today), 1);
      expect(afterMinus?.isCompletedOn(env.today), isFalse);

      await _tapVisible(
        tester,
        find.descendant(of: row, matching: find.text('Walk')),
      );
      expect(calls.last, 'HapticFeedbackType.lightImpact');
      expect(find.text('Habit details'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller
            ?.text,
        'Walk',
      );
      expect(calls, hasLength(4));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows loading skeleton state', (tester) async {
    final env = await _createEnv();
    final controller = StreamController<List<HabitItem>>();
    addTearDown(controller.close);
    await _pumpHabits(
      tester,
      env,
      extraOverrides: [habitsProvider.overrideWith((ref) => controller.stream)],
    );
    expect(find.byType(LockinSkeleton), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows error state and retries', (tester) async {
    var attempts = 0;
    final env = await _createEnv();
    await _pumpHabits(
      tester,
      env,
      extraOverrides: [
        habitsProvider.overrideWith((ref) {
          attempts++;
          return Stream<List<HabitItem>>.error(StateError('habits failed'));
        }),
      ],
    );
    expect(find.text('Habits could not load'), findsOneWidget);
    expect(find.text('Try loading your habits again.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    final before = attempts;
    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    await tester.pumpAndSettle();
    expect(attempts, greaterThan(before));
    expect(find.text('Habits could not load'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows empty state with create actions', (tester) async {
    final env = await _createEnv();
    await _pumpHabits(tester, env);
    expect(find.text('No habits here yet'), findsOneWidget);
    expect(
      find.text('Create a recurring habit and start building consistency.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.repeat), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'New habit'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'New habit'));
    await tester.pumpAndSettle();
    expect(find.text('Save habit'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('No habits here yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'creates and validates a habit with Quiet Ledger form controls and haptics',
    (tester) async {
      final env = await _createEnv();
      final work = await env.createCategory('Work');
      final calls = _recordHaptics(tester);
      await _pumpHabits(tester, env);
      expect(calls, isEmpty);

      await tester.tap(find.byTooltip('New habit'));
      await tester.pumpAndSettle();
      expect(calls, ['HapticFeedbackType.lightImpact']);
      expect(find.text('New habit'), findsOneWidget);
      expect(find.text('Consistency system'), findsNothing);
      final appBarTitle = tester.widget<Text>(find.text('New habit'));
      expect(appBarTitle.style?.fontFamily, 'Archivo');
      expect(appBarTitle.style?.fontSize, 16);
      expect(find.text('2026-12-22'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Save habit'), findsOneWidget);

      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Save habit'),
      );
      expect(find.text('A habit name is required.'), findsOneWidget);
      expect(calls, hasLength(1));

      await tester.enterText(find.byType(TextFormField).first, 'Read daily');
      await tester.enterText(
        find.widgetWithText(TextField, 'Notes (optional)'),
        'Evening pages',
      );
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.text('Days'));
      expect(
        find.byKey(const ValueKey<String>('habit-weekday-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('habit-weekday-7')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilterChip>(
              find.byKey(const ValueKey<String>('habit-weekday-1')),
            )
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<FilterChip>(
              find.byKey(const ValueKey<String>('habit-weekday-6')),
            )
            .selected,
        isFalse,
      );
      await _tapVisible(
        tester,
        find.byKey(const ValueKey<String>('habit-weekday-6')),
      );
      expect(
        tester
            .widget<FilterChip>(
              find.byKey(const ValueKey<String>('habit-weekday-6')),
            )
            .selected,
        isTrue,
      );

      await _tapVisible(tester, find.text('Weekly'));
      expect(find.text('Times per week (1–7)'), findsOneWidget);
      final frequencyField = find.widgetWithText(
        TextFormField,
        'Times per week (1–7)',
      );
      await tester.enterText(frequencyField, '9');
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Save habit'),
      );
      expect(find.text('Choose between 1 and 7 times.'), findsOneWidget);
      await tester.enterText(frequencyField, '3');
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.text('High'));
      await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Work'));
      await _tapVisible(tester, find.byType(Switch));
      expect(find.text('Enable notifications?'), findsOneWidget);
      expect(
        find.text(
          'Lockin needs notification permission to remind you when this habit is scheduled.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Not now'));
      await tester.pumpAndSettle();
      expect(find.text('Enable notifications?'), findsNothing);
      expect(
        tester
            .widget<SegmentedButton<Priority>>(
              find.byType(SegmentedButton<Priority>),
            )
            .selected,
        {Priority.high},
      );
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Work'))
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<SegmentedButton<RecurrenceType>>(
              find.byType(SegmentedButton<RecurrenceType>),
            )
            .selected,
        {RecurrenceType.timesPerWeek},
      );

      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Save habit'),
      );
      expect(find.text('Read daily'), findsOneWidget);
      final rows = await (env.database.select(
        env.database.commitments,
      )..where((row) => row.title.equals('Read daily'))).get();
      expect(rows, hasLength(1));
      final saved = rows.single;
      expect(saved.notes, 'Evening pages');
      expect(saved.priority, Priority.high);
      expect(saved.categoryId, work.id);
      expect(saved.recurrenceType, RecurrenceType.timesPerWeek);
      expect(saved.recurrenceTimesPerWeek, 3);

      expect(calls, [
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.mediumImpact',
      ]);

      await tester.tap(find.byTooltip('New habit'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Unsaved habit');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      expect(
        find.text('Your unsaved habit changes will be lost.'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsNothing);
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller
            ?.text,
        'Unsaved habit',
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
      await tester.pumpAndSettle();
      expect(find.text('Habits'), findsOneWidget);
      expect(find.text('Unsaved habit'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('edits details, reminders, archive, and delete flows', (
    tester,
  ) async {
    final env = await _createEnv();
    final habit = await env.habits.create(
      title: 'Journal',
      notes: 'Three lines',
      startDate: env.today,
      recurrence: Recurrence.daily(),
      priority: Priority.medium,
    );
    final other = await env.habits.create(
      title: 'Stretch',
      startDate: env.today,
      recurrence: Recurrence.daily(),
    );
    final reminders = _FakeReminderRepository([
      Reminder(
        id: 'rem-1',
        commitmentId: habit.id,
        type: ReminderType.habit,
        enabled: true,
        hour: 8,
        minute: 30,
      ),
    ]);
    final calls = _recordHaptics(tester);
    await _pumpHabits(
      tester,
      env,
      extraOverrides: [reminderRepositoryProvider.overrideWithValue(reminders)],
    );

    await _tapVisible(tester, find.text('Journal'));
    expect(calls.last, 'HapticFeedbackType.lightImpact');
    expect(find.text('Habit details'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller
          ?.text,
      'Journal',
    );
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Notes (optional)'))
          .controller
          ?.text,
      'Three lines',
    );
    expect(find.textContaining('Remind me at'), findsOneWidget);
    expect(find.text('Change reminder time'), findsOneWidget);
    expect(find.byTooltip('Remove reminder'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('Habits'), findsOneWidget);

    await _tapVisible(tester, find.text('Journal'));
    await tester.enterText(find.byType(TextFormField).first, 'Journal updated');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Habits'), findsOneWidget);
    expect((await env.habits.getById(habit.id))?.commitment.title, 'Journal');

    await _tapVisible(tester, find.text('Journal'));
    await tester.enterText(find.byType(TextFormField).first, 'Journal updated');
    await tester.enterText(
      find.widgetWithText(TextField, 'Notes (optional)'),
      'Five lines',
    );
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save habit'));
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('Journal updated'), findsOneWidget);
    final updated = await env.habits.getById(habit.id);
    expect(updated?.commitment.title, 'Journal updated');
    expect(updated?.commitment.notes, 'Five lines');
    expect(reminders.saved, [(habit.id, 8, 30)]);

    await _tapVisible(tester, find.text('Journal updated'));
    await _tapVisible(tester, find.byTooltip('Remove reminder'));
    expect(find.byTooltip('Remove reminder'), findsNothing);
    await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save habit'));
    expect(reminders.removed, contains(habit.id));

    await _tapVisible(tester, find.text('Journal updated'));
    await tester.tap(find.byTooltip('Habit actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive').last);
    await tester.pumpAndSettle();
    expect(find.text('Archive habit?'), findsOneWidget);
    expect(
      find.text(
        'Archived habits leave your active list. Their history remains saved.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(await env.habits.getById(habit.id), isNotNull);

    await tester.tap(find.byTooltip('Habit actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('Journal updated'), findsNothing);
    expect(await env.habits.getById(habit.id), isNull);

    await _tapVisible(tester, find.text('Stretch'));
    await tester.tap(find.byTooltip('Habit actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Delete Stretch?'), findsOneWidget);
    expect(
      find.text('This habit and its completion history will be deleted.'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('Stretch'), findsNothing);
    expect(await env.habits.getById(other.id), isNull);
    expect(
      calls,
      containsAllInOrder([
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.selectionClick',
      ]),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows form loading skeleton', (tester) async {
    final env = await _createEnv();
    await env.habits.create(
      title: 'Gated habit',
      startDate: env.today,
      recurrence: Recurrence.daily(),
    );
    final gate = Completer<void>();
    final gated = _GatedHabitRepository(env.habits, gate);
    addTearDown(() async {
      if (!gate.isCompleted) gate.complete();
    });
    await _pumpHabits(
      tester,
      env,
      extraOverrides: [habitRepositoryProvider.overrideWithValue(gated)],
    );
    await tester.tap(find.text('Gated habit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Habit details'), findsOneWidget);
    expect(find.byType(LockinSkeleton), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(LockinSkeleton), findsNothing);
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller
          ?.text,
      'Gated habit',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('handles form load errors and retry', (tester) async {
    final env = await _createEnv();
    await env.habits.create(
      title: 'Flaky habit',
      startDate: env.today,
      recurrence: Recurrence.daily(),
    );
    final flaky = _FlakyHabitRepository(env.habits);
    await _pumpHabits(
      tester,
      env,
      extraOverrides: [habitRepositoryProvider.overrideWithValue(flaky)],
    );
    await _tapVisible(tester, find.text('Flaky habit'));
    expect(find.text('Could not load habit'), findsOneWidget);
    expect(find.text('Could not load this habit.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsWidgets);
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller
          ?.text,
      'Flaky habit',
    );
    expect(flaky.calls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows unavailable habit state with back action', (tester) async {
    final env = await _createEnv();
    await env.habits.create(
      title: 'Missing habit',
      startDate: env.today,
      recurrence: Recurrence.daily(),
    );
    await _pumpHabits(
      tester,
      env,
      extraOverrides: [
        habitRepositoryProvider.overrideWithValue(
          _MissingHabitRepository(env.habits),
        ),
      ],
    );
    await _tapVisible(tester, find.text('Missing habit'));
    expect(find.text('Habit unavailable'), findsOneWidget);
    expect(find.text('This habit is unavailable.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Back to habits'));
    await tester.pumpAndSettle();
    expect(find.text('Habits'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows permission denial when enabling a reminder', (
    tester,
  ) async {
    final env = await _createEnv();
    final calls = _recordHaptics(tester);
    await _pumpHabits(tester, env);
    await tester.tap(find.byTooltip('New habit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Reminder habit');
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byType(Switch));
    expect(find.text('Enable notifications?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(
      find.text('Notifications are off, so this reminder cannot be delivered.'),
      findsOneWidget,
    );
    expect(find.text('Open settings'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(calls, [
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.selectionClick',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits 320px at 200% text and caps list and form widths', (
    tester,
  ) async {
    final env = await _createEnv();
    final work = await env.createCategory('Work');
    await env.habits.create(
      title: 'Review the weekly plan and walk around the park before lunch',
      notes: 'Bring water and the printed checklist for every category',
      startDate: env.today,
      recurrence: Recurrence.onWeekdays({1, 2, 3, 4, 5}),
      targetCount: 2,
      priority: Priority.high,
      categoryId: work.id,
    );

    await _pumpHabits(tester, env, size: const Size(320, 640), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Habits'), findsOneWidget);
    expect(find.byType(Card), findsNothing);
    final stepperButtons = find.byType(IconButton);
    for (final element in stepperButtons.evaluate()) {
      final size = tester.getSize(find.byWidget(element.widget));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    final addButton = find.ancestor(
      of: find.byIcon(Icons.add),
      matching: find.byType(IconButton),
    );
    expect(tester.getSize(addButton.first).width, greaterThanOrEqualTo(48));

    await tester.tap(find.byTooltip('New habit'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('New habit'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save habit'));
    expect(find.text('Save habit'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await _tapVisible(
      tester,
      find.textContaining('Review the weekly plan').first,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Habit details'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await _pumpHabits(tester, env, size: const Size(1024, 800));
    final listBody = tester.widget<ConstrainedBox>(
      find.byKey(const ValueKey<String>('lockin_page_content')),
    );
    expect(listBody.constraints.maxWidth, 720);
    await tester.tap(find.byTooltip('New habit'));
    await tester.pumpAndSettle();
    final formBody = tester.widget<ConstrainedBox>(
      find.byKey(const ValueKey<String>('lockin_page_content')),
    );
    expect(formBody.constraints.maxWidth, 560);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'suppresses Habits and form haptics when preference is disabled',
    (tester) async {
      final env = await _createEnv();
      await env.createCategory('Work');
      await env.habits.create(
        title: 'Walk',
        startDate: env.today,
        recurrence: Recurrence.daily(),
        targetCount: 2,
      );
      final calls = _recordHaptics(tester);
      await _pumpHabits(tester, env, hapticsEnabled: false);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey<String>('habit-filter-dueToday')),
      );
      final row = _rowFor('Walk');
      await _tapVisible(
        tester,
        find.descendant(
          of: row,
          matching: find.byTooltip('Increase completion count'),
        ),
      );
      await _tapVisible(
        tester,
        find.descendant(of: row, matching: find.text('Walk')),
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('New habit'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Quiet habit');
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.text('Days'));
      await _tapVisible(tester, find.text('Weekly'));
      await _tapVisible(tester, find.text('High'));
      await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Work'));
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Save habit'),
      );
      expect(find.text('Habits'), findsOneWidget);
      expect(find.text('Quiet habit'), findsOneWidget);
      expect(calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}

Finder _rowFor(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(HabitTile));

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

List<String> _recordHaptics(WidgetTester tester) {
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
  return calls;
}

class _Env {
  _Env({
    required this.database,
    required this.clock,
    required this.habits,
    required this.categories,
  });

  final AppDatabase database;
  final _MutableClock clock;
  final DriftHabitRepository habits;
  final DriftCategoryRepository categories;
  final CalendarDate today = CalendarDate(2026, 12, 22);

  Future<Category> createCategory(String name) => categories.create(
    Category(
      id: '',
      name: name,
      colorValue: 0xff123456,
      createdAt: clock.now(),
    ),
  );
}

Future<_Env> _createEnv() async {
  final database = AppDatabase.forExecutor(NativeDatabase.memory());
  await database.customSelect('SELECT 1').get();
  addTearDown(database.close);
  final clock = _MutableClock(DateTime(2026, 12, 22, 9));
  final completions = DriftCompletionRepository(database, clock);
  return _Env(
    database: database,
    clock: clock,
    habits: DriftHabitRepository(database, clock, completions),
    categories: DriftCategoryRepository(database, clock),
  );
}

Future<GoRouter> _pumpHabits(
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
    initialLocation: '/habits',
    routes: [
      GoRoute(
        path: '/habits',
        builder: (context, state) => const HabitsScreen(),
      ),
      GoRoute(
        path: '/habits/new',
        builder: (context, state) => const HabitFormScreen(),
      ),
      GoRoute(
        path: '/habits/:id',
        builder: (context, state) =>
            HabitFormScreen(habitId: state.pathParameters['id']),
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

class _MutableClock implements Clock {
  _MutableClock(this.instant);

  DateTime instant;

  @override
  DateTime now() => instant;

  void advance(Duration duration) {
    instant = instant.add(duration);
  }
}

class _FakeReminderRepository implements ReminderRepository {
  _FakeReminderRepository(Iterable<Reminder> initial) {
    for (final reminder in initial) {
      _items[reminder.commitmentId] = reminder;
    }
  }

  final Map<String, Reminder> _items = {};
  final List<(String, int, int)> saved = [];
  final List<String> removed = [];
  final List<String> disabled = [];

  @override
  Future<Reminder?> getForCommitment(String id) async => _items[id];

  @override
  Future<Reminder> saveHabitReminder(
    String habitId,
    int hour,
    int minute,
  ) async {
    saved.add((habitId, hour, minute));
    final existing = _items[habitId];
    final reminder = Reminder(
      id: existing?.id ?? 'rem-$habitId',
      commitmentId: habitId,
      type: ReminderType.habit,
      enabled: true,
      hour: hour,
      minute: minute,
    );
    _items[habitId] = reminder;
    return reminder;
  }

  @override
  Future<Reminder> saveTaskReminder(String taskId, DateTime scheduledAt) async {
    final reminder = Reminder(
      id: 'rem-$taskId',
      commitmentId: taskId,
      type: ReminderType.oneTime,
      enabled: true,
      scheduledAt: scheduledAt.toUtc(),
    );
    _items[taskId] = reminder;
    return reminder;
  }

  @override
  Future<void> disable(String commitmentId) async {
    disabled.add(commitmentId);
    final existing = _items[commitmentId];
    if (existing != null) {
      _items[commitmentId] = Reminder(
        id: existing.id,
        commitmentId: existing.commitmentId,
        type: existing.type,
        enabled: false,
        scheduledAt: existing.scheduledAt,
        hour: existing.hour,
        minute: existing.minute,
      );
    }
  }

  @override
  Future<void> remove(String commitmentId) async {
    removed.add(commitmentId);
    _items.remove(commitmentId);
  }

  @override
  Future<void> restoreAll() async {}

  @override
  Future<bool> hasEnabledReminders() async =>
      _items.values.any((reminder) => reminder.enabled);

  @override
  Future<void> refreshForCommitment(String commitmentId) async {}
}

class _GatedHabitRepository implements HabitRepository {
  _GatedHabitRepository(this.delegate, this.gate);

  final HabitRepository delegate;
  final Completer<void> gate;

  @override
  Stream<List<HabitItem>> watchHabits(HabitQuery query) =>
      delegate.watchHabits(query);

  @override
  Future<HabitItem?> getById(String id) async {
    await gate.future;
    return delegate.getById(id);
  }

  @override
  Future<Commitment> create({
    required String title,
    String? notes,
    required CalendarDate startDate,
    required Recurrence recurrence,
    int targetCount = 1,
    Priority priority = Priority.none,
    String? categoryId,
  }) => delegate.create(
    title: title,
    notes: notes,
    startDate: startDate,
    recurrence: recurrence,
    targetCount: targetCount,
    priority: priority,
    categoryId: categoryId,
  );

  @override
  Future<Commitment> update(Commitment habit) => delegate.update(habit);

  @override
  Future<void> archive(String id) => delegate.archive(id);

  @override
  Future<void> delete(String id) => delegate.delete(id);

  @override
  Future<void> recordCompletion({
    required String habitId,
    required CalendarDate date,
    required int count,
  }) => delegate.recordCompletion(habitId: habitId, date: date, count: count);

  @override
  Future<void> removeCompletion(String habitId, CalendarDate date) =>
      delegate.removeCompletion(habitId, date);
}

class _FlakyHabitRepository implements HabitRepository {
  _FlakyHabitRepository(this.delegate);

  final HabitRepository delegate;
  int calls = 0;

  @override
  Stream<List<HabitItem>> watchHabits(HabitQuery query) =>
      delegate.watchHabits(query);

  @override
  Future<HabitItem?> getById(String id) async {
    calls++;
    if (calls == 1) throw Exception('broken');
    return delegate.getById(id);
  }

  @override
  Future<Commitment> create({
    required String title,
    String? notes,
    required CalendarDate startDate,
    required Recurrence recurrence,
    int targetCount = 1,
    Priority priority = Priority.none,
    String? categoryId,
  }) => delegate.create(
    title: title,
    notes: notes,
    startDate: startDate,
    recurrence: recurrence,
    targetCount: targetCount,
    priority: priority,
    categoryId: categoryId,
  );

  @override
  Future<Commitment> update(Commitment habit) => delegate.update(habit);

  @override
  Future<void> archive(String id) => delegate.archive(id);

  @override
  Future<void> delete(String id) => delegate.delete(id);

  @override
  Future<void> recordCompletion({
    required String habitId,
    required CalendarDate date,
    required int count,
  }) => delegate.recordCompletion(habitId: habitId, date: date, count: count);

  @override
  Future<void> removeCompletion(String habitId, CalendarDate date) =>
      delegate.removeCompletion(habitId, date);
}

class _MissingHabitRepository implements HabitRepository {
  _MissingHabitRepository(this.delegate);

  final HabitRepository delegate;

  @override
  Stream<List<HabitItem>> watchHabits(HabitQuery query) =>
      delegate.watchHabits(query);

  @override
  Future<HabitItem?> getById(String id) async => null;

  @override
  Future<Commitment> create({
    required String title,
    String? notes,
    required CalendarDate startDate,
    required Recurrence recurrence,
    int targetCount = 1,
    Priority priority = Priority.none,
    String? categoryId,
  }) => delegate.create(
    title: title,
    notes: notes,
    startDate: startDate,
    recurrence: recurrence,
    targetCount: targetCount,
    priority: priority,
    categoryId: categoryId,
  );

  @override
  Future<Commitment> update(Commitment habit) => delegate.update(habit);

  @override
  Future<void> archive(String id) => delegate.archive(id);

  @override
  Future<void> delete(String id) => delegate.delete(id);

  @override
  Future<void> recordCompletion({
    required String habitId,
    required CalendarDate date,
    required int count,
  }) => delegate.recordCompletion(habitId: habitId, date: date, count: count);

  @override
  Future<void> removeCompletion(String habitId, CalendarDate date) =>
      delegate.removeCompletion(habitId, date);
}
