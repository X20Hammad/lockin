// Widget tests for the Quiet Ledger Tasks list, rows, and create/edit form.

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
import 'package:lockin/core/database/app_database.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/category.dart';
import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/domain/commitment.dart';
import 'package:lockin/core/domain/enums.dart';
import 'package:lockin/core/domain/exceptions.dart';
import 'package:lockin/core/providers/clock_provider.dart';
import 'package:lockin/core/providers/database_providers.dart';
import 'package:lockin/core/providers/shared_preferences_provider.dart';
import 'package:lockin/core/theme/app_theme.dart';
import 'package:lockin/core/theme/lockin_colors.dart';
import 'package:lockin/core/widgets/lockin_motion.dart';
import 'package:lockin/features/reminders/application/reminder_providers.dart';
import 'package:lockin/features/reminders/domain/reminder.dart';
import 'package:lockin/features/reminders/domain/reminder_repository.dart';
import 'package:lockin/features/tasks/application/tasks_providers.dart';
import 'package:lockin/features/tasks/data/drift_task_repository.dart';
import 'package:lockin/features/tasks/domain/task_item.dart';
import 'package:lockin/features/tasks/domain/task_query.dart';
import 'package:lockin/features/tasks/domain/task_repository.dart';
import 'package:lockin/features/tasks/presentation/task_form_screen.dart';
import 'package:lockin/features/tasks/presentation/tasks_screen.dart';
import 'package:lockin/features/tasks/presentation/widgets/task_tile.dart';

void main() {
  testWidgets('renders header, filter lane, and grouped rows in both themes', (
    tester,
  ) async {
    final env = await _createEnv();
    final work = await env.createCategory('Work');
    await env.tasks.create(
      title: 'Renew insurance',
      notes: 'Policy number 123',
      dueDate: env.today.addDays(-1),
      priority: Priority.high,
      categoryId: work.id,
    );
    await env.tasks.create(
      title: 'Write report',
      dueDate: env.today,
      priority: Priority.medium,
    );
    await env.tasks.create(
      title: 'Plan sprint',
      dueDate: env.today.addDays(3),
      priority: Priority.low,
    );
    await env.tasks.create(title: 'Read docs');

    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      final colors = theme.extension<LockinColors>()!;
      await _pumpTasks(tester, env, theme: theme);

      final pageTitle = tester.widget<Text>(find.text('Tasks'));
      expect(pageTitle.style?.color, colors.ink);
      expect(pageTitle.style?.fontFamily, 'Newsreader');
      expect(pageTitle.style?.fontSize, 32);
      expect(find.text('MISSION CONTROL'), findsNothing);

      expect(find.byType(Card), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      expect(
        find.byKey(const ValueKey<String>('task-filter-open')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('task-filter-completed')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('task-filter-all')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('task-filter-category-button')),
        findsOneWidget,
      );
      expect(find.text('Category: All'), findsOneWidget);
      final openChip = tester.widget<ChoiceChip>(
        find.byKey(const ValueKey<String>('task-filter-open')),
      );
      expect(openChip.selected, isTrue);
      expect(openChip.selectedColor, colors.ink);

      expect(find.text('OVERDUE'), findsOneWidget);
      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text('UPCOMING'), findsOneWidget);
      expect(find.text('NO DUE DATE'), findsOneWidget);
      expect(find.text('Renew insurance'), findsOneWidget);
      expect(find.text('Write report'), findsOneWidget);
      expect(find.text('Plan sprint'), findsOneWidget);
      expect(find.text('Read docs'), findsOneWidget);

      final rowTitle = tester.widget<AnimatedDefaultTextStyle>(
        find
            .descendant(
              of: _rowFor('Write report'),
              matching: find.byType(AnimatedDefaultTextStyle),
            )
            .first,
      );
      expect(rowTitle.style.color, colors.ink);
      expect(rowTitle.style.fontFamily, 'Archivo');
      expect(rowTitle.style.fontSize, 16);

      final overdueRow = _rowFor('Renew insurance');
      expect(
        tester.getSize(
          find.descendant(of: overdueRow, matching: find.byType(Checkbox)),
        ),
        const Size(48, 48),
      );
      expect(tester.getSize(overdueRow).height, greaterThanOrEqualTo(64));
      expect(
        find.descendant(of: overdueRow, matching: find.byType(Card)),
        findsNothing,
      );
      expect(
        find.descendant(of: overdueRow, matching: find.byType(Chip)),
        findsNothing,
      );
      expect(find.text('Policy number 123'), findsOneWidget);
      expect(find.text('High priority'), findsOneWidget);
      expect(find.text('Medium priority'), findsOneWidget);
      expect(find.text('Low priority'), findsOneWidget);
      final yesterday = tester.widget<Text>(find.text('Yesterday'));
      expect(yesterday.style?.color, colors.danger);
      expect(yesterday.style?.fontSize, 13);
      expect(find.text('Overdue'), findsOneWidget);
      expect(
        find.descendant(of: overdueRow, matching: find.text('Work')),
        findsOneWidget,
      );
      final highFlag = tester.widget<Icon>(
        find.descendant(
          of: overdueRow,
          matching: find.byIcon(Icons.flag_outlined),
        ),
      );
      expect(highFlag.color, colors.danger);
      expect(highFlag.size, 16);
      final divider = tester.widget<Divider>(
        find.descendant(of: overdueRow, matching: find.byType(Divider)),
      );
      expect(divider.indent, 52);
      expect(divider.color, colors.border);

      final focusButton = find.ancestor(
        of: find.byIcon(Icons.center_focus_strong),
        matching: find.byType(IconButton),
      );
      final focusSize = tester.getSize(focusButton.first);
      expect(focusSize.width, greaterThanOrEqualTo(48));
      expect(focusSize.height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('filters by completion and category, and sorts task groups', (
    tester,
  ) async {
    final env = await _createEnv();
    final work = await env.createCategory('Work');
    final alpha = await env.tasks.create(
      title: 'Alpha task',
      dueDate: env.today.addDays(-1),
      priority: Priority.high,
      categoryId: work.id,
    );
    env.clock.advance(const Duration(minutes: 1));
    await env.tasks.create(
      title: 'Beta task',
      dueDate: env.today,
      priority: Priority.low,
    );
    env.clock.advance(const Duration(minutes: 1));
    await env.tasks.create(title: 'Gamma task', priority: Priority.medium);
    env.clock.advance(const Duration(minutes: 1));
    final done = await env.tasks.create(title: 'Done task', dueDate: env.today);
    await env.tasks.setCompleted(done.id, true);

    await _pumpTasks(tester, env);
    expect(find.text('OVERDUE'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('NO DUE DATE'), findsOneWidget);
    expect(find.text('Done task'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Alpha task')).dy,
      lessThan(tester.getTopLeft(find.text('Beta task')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Beta task')).dy,
      lessThan(tester.getTopLeft(find.text('Gamma task')).dy),
    );

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-category-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey<String>('task-filter-category-${work.id}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Alpha task'), findsOneWidget);
    expect(find.text('Beta task'), findsNothing);
    expect(find.text('Gamma task'), findsNothing);
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-category-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('task-filter-category-all')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Beta task'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-completed')),
    );
    expect(find.text('Done task'), findsOneWidget);
    expect(find.text('Alpha task'), findsNothing);
    expect(find.text('OVERDUE'), findsNothing);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-all')),
    );
    expect(find.text('Done task'), findsOneWidget);
    expect(find.text('OVERDUE'), findsNothing);
    expect(find.text('TODAY'), findsNothing);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-open')),
    );
    await _chooseSort(tester, 'Priority');
    expect(find.text('OVERDUE'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Alpha task')).dy,
      lessThan(tester.getTopLeft(find.text('Gamma task')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Gamma task')).dy,
      lessThan(tester.getTopLeft(find.text('Beta task')).dy),
    );

    await _chooseSort(tester, 'Newest');
    expect(
      tester.getTopLeft(find.text('Gamma task')).dy,
      lessThan(tester.getTopLeft(find.text('Beta task')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Beta task')).dy,
      lessThan(tester.getTopLeft(find.text('Alpha task')).dy),
    );

    await _chooseSort(tester, 'Due date');
    expect(find.text('OVERDUE'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('NO DUE DATE'), findsOneWidget);
    expect(alpha.id, isNotEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows empty states and clears active filters', (tester) async {
    final env = await _createEnv();
    final work = await env.createCategory('Work');
    await _pumpTasks(tester, env);

    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.byIcon(Icons.task_alt), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'New task'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'New task'));
    await tester.pumpAndSettle();
    expect(find.text('New task'), findsOneWidget);
    expect(find.text('Save task'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Tasks'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-completed')),
    );
    expect(find.text('No completed tasks yet'), findsOneWidget);
    expect(find.text('Completed tasks will appear here.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'New task'), findsNothing);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-all')),
    );
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-category-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey<String>('task-filter-category-${work.id}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No tasks match these filters'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('No tasks yet'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(
            find.byKey(const ValueKey<String>('task-filter-open')),
          )
          .selected,
      isTrue,
    );
    expect(find.text('Category: All'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows skeleton loading state', (tester) async {
    final env = await _createEnv();
    final controller = StreamController<List<TaskItem>>();
    addTearDown(controller.close);
    await _pumpTasks(
      tester,
      env,
      extraOverrides: [tasksProvider.overrideWith((ref) => controller.stream)],
    );
    expect(find.byType(LockinSkeleton), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows task error state and retries', (tester) async {
    var attempts = 0;
    final errorEnv = await _createEnv();
    await _pumpTasks(
      tester,
      errorEnv,
      extraOverrides: [
        tasksProvider.overrideWith((ref) {
          attempts++;
          return Stream<List<TaskItem>>.error(StateError('tasks failed'));
        }),
      ],
    );
    expect(find.text("Tasks couldn't load."), findsOneWidget);
    expect(
      find.text('Try again. Your data is stored on this device.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    final before = attempts;
    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    await tester.pumpAndSettle();
    expect(attempts, greaterThan(before));
    expect(find.text("Tasks couldn't load."), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('completes and deletes tasks with confirmation', (tester) async {
    final env = await _createEnv();
    final task = await env.tasks.create(
      title: 'Write report',
      dueDate: env.today,
    );
    final colors = AppTheme.lightTheme.extension<LockinColors>()!;
    final calls = _recordHaptics(tester);
    await _pumpTasks(tester, env);
    expect(calls, isEmpty);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-all')),
    );
    expect(calls, ['HapticFeedbackType.selectionClick']);

    final checkbox = find.descendant(
      of: _rowFor('Write report'),
      matching: find.byType(Checkbox),
    );
    await _tapVisible(tester, checkbox);
    expect((await env.tasks.getById(task.id))?.isCompleted, isTrue);
    expect(calls.last, 'HapticFeedbackType.mediumImpact');
    final completedStyle = tester.widget<AnimatedDefaultTextStyle>(
      find
          .descendant(
            of: _rowFor('Write report'),
            matching: find.byType(AnimatedDefaultTextStyle),
          )
          .first,
    );
    expect(completedStyle.style.color, colors.inkSecondary);
    expect(completedStyle.style.decoration, TextDecoration.lineThrough);

    await _tapVisible(tester, checkbox);
    expect((await env.tasks.getById(task.id))?.isCompleted, isFalse);
    expect(calls.last, 'HapticFeedbackType.selectionClick');
    final openStyle = tester.widget<AnimatedDefaultTextStyle>(
      find
          .descendant(
            of: _rowFor('Write report'),
            matching: find.byType(AnimatedDefaultTextStyle),
          )
          .first,
    );
    expect(openStyle.style.color, colors.ink);
    expect(openStyle.style.decoration, TextDecoration.none);
    expect(calls, hasLength(3));

    await tester.drag(_rowFor('Write report'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete Write report?'), findsOneWidget);
    expect(
      find.text('This task and its completion history will be deleted.'),
      findsOneWidget,
    );
    expect(calls.last, 'HapticFeedbackType.lightImpact');
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(await env.tasks.getById(task.id), isNotNull);
    expect(calls, hasLength(4));

    await tester.drag(_rowFor('Write report'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete Write report?'), findsOneWidget);
    expect(calls.last, 'HapticFeedbackType.lightImpact');
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(calls.last, 'HapticFeedbackType.selectionClick');
    expect(await env.tasks.getById(task.id), isNull);
    expect(find.text('Write report'), findsNothing);
    expect(calls, hasLength(6));
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens edit, creates, and focuses tasks from the list', (
    tester,
  ) async {
    final env = await _createEnv();
    await env.tasks.create(title: 'Edit me', dueDate: env.today);
    final router = await _pumpTasks(tester, env);

    await tester.tap(find.text('Edit me'));
    await tester.pumpAndSettle();
    expect(find.text('Edit task'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller?.text,
      'Edit me',
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Tasks'), findsOneWidget);

    await tester.tap(find.byTooltip('Focus on Edit me'));
    await tester.pumpAndSettle();
    expect(find.text('Focus destination'), findsOneWidget);

    router.go('/tasks');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('New task'));
    await tester.pumpAndSettle();
    expect(find.text('New task'), findsOneWidget);
    expect(find.text('Save task'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Tasks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'creates and validates a task with Quiet Ledger form controls and haptics',
    (tester) async {
      final env = await _createEnv();
      final work = await env.createCategory('Work');
      final calls = _recordHaptics(tester);
      await _pumpTasks(tester, env);
      expect(calls, isEmpty);

      await tester.tap(find.byTooltip('New task'));
      await tester.pumpAndSettle();
      expect(calls, ['HapticFeedbackType.lightImpact']);
      expect(find.text('New task'), findsOneWidget);
      final appBarTitle = tester.widget<Text>(find.text('New task'));
      expect(appBarTitle.style?.fontFamily, 'Archivo');
      expect(appBarTitle.style?.fontSize, 16);

      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save task'));
      expect(find.text('A title is required.'), findsOneWidget);
      expect(find.text('Add a task title before saving.'), findsOneWidget);
      expect(calls, hasLength(1));

      await tester.enterText(find.byType(TextFormField), 'Prepare tax return');
      await tester.enterText(
        find.widgetWithText(TextField, 'Notes (optional)'),
        'Gather receipts first',
      );
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Today'));
      await _tapVisible(tester, find.text('High'));
      await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Work'));
      await _tapVisible(tester, find.byType(Switch));
      expect(find.text('Enable notifications?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Not now'));
      await tester.pumpAndSettle();
      expect(find.text('Enable notifications?'), findsNothing);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Today'))
            .selected,
        isTrue,
      );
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

      await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save task'));

      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Prepare tax return'), findsOneWidget);
      expect(find.text('Gather receipts first'), findsOneWidget);
      expect(find.text('High priority'), findsOneWidget);
      final rows = await (env.database.select(
        env.database.commitments,
      )..where((row) => row.title.equals('Prepare tax return'))).get();
      expect(rows, hasLength(1));
      final saved = rows.single;
      expect(saved.notes, 'Gather receipts first');
      expect(saved.dueDate, env.today.format());
      expect(saved.priority, Priority.high);
      expect(saved.categoryId, work.id);

      expect(calls, [
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.mediumImpact',
      ]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'edits a task, handles discard, completion, archive, and delete actions',
    (tester) async {
      final env = await _createEnv();
      final work = await env.createCategory('Work');
      final draft = await env.tasks.create(
        title: 'Draft',
        notes: 'Initial notes',
        dueDate: env.today,
        priority: Priority.medium,
        categoryId: work.id,
      );
      final other = await env.tasks.create(title: 'Other task');
      await _pumpTasks(tester, env);

      await tester.tap(find.text('Draft'));
      await tester.pumpAndSettle();
      expect(find.text('Edit task'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField))
            .controller
            ?.text,
        'Draft',
      );
      expect(
        tester
            .widget<TextField>(
              find.widgetWithText(TextField, 'Notes (optional)'),
            )
            .controller
            ?.text,
        'Initial notes',
      );
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Today'))
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<SegmentedButton<Priority>>(
              find.byType(SegmentedButton<Priority>),
            )
            .selected,
        {Priority.medium},
      );
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Work'))
            .selected,
        isTrue,
      );

      await tester.enterText(find.byType(TextFormField), 'Draft updated');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsNothing);
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField))
            .controller
            ?.text,
        'Draft updated',
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
      await tester.pumpAndSettle();
      expect(find.text('Tasks'), findsOneWidget);
      expect((await env.tasks.getById(draft.id))?.commitment.title, 'Draft');

      await tester.tap(find.text('Draft'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Task actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark as completed').last);
      await tester.pumpAndSettle();
      expect((await env.tasks.getById(draft.id))?.isCompleted, isTrue);
      await tester.tap(find.byTooltip('Task actions'));
      await tester.pumpAndSettle();
      expect(find.text('Mark as open'), findsOneWidget);
      await tester.tap(find.text('Mark as open').last);
      await tester.pumpAndSettle();
      expect((await env.tasks.getById(draft.id))?.isCompleted, isFalse);

      await tester.tap(find.byTooltip('Task actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Archive task').last);
      await tester.pumpAndSettle();
      expect(find.text('Archive task?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(await env.tasks.getById(draft.id), isNotNull);

      await tester.tap(find.byTooltip('Task actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Archive task').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Archive'));
      await tester.pumpAndSettle();
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Draft'), findsNothing);
      expect(await env.tasks.getById(draft.id), isNull);

      await tester.tap(find.text('Other task'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Task actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete task').last);
      await tester.pumpAndSettle();
      expect(find.text('Delete Other task?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Other task'), findsNothing);
      expect(await env.tasks.getById(other.id), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows form loading skeleton state', (tester) async {
    final env = await _createEnv();
    await env.tasks.create(title: 'Loaded task', dueDate: env.today);
    final gate = Completer<void>();
    addTearDown(() async {
      if (!gate.isCompleted) gate.complete();
    });
    await _pumpTasks(
      tester,
      env,
      extraOverrides: [
        taskRepositoryProvider.overrideWithValue(
          _GatedTaskRepository(env.tasks, gate),
        ),
      ],
    );
    await tester.tap(find.text('Loaded task'));
    await tester.pumpAndSettle();
    expect(find.text('Edit task'), findsOneWidget);
    expect(find.byType(LockinSkeleton), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(LockinSkeleton), findsNothing);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller?.text,
      'Loaded task',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows task form unavailable error and returns to tasks', (
    tester,
  ) async {
    final errorEnv = await _createEnv();
    await errorEnv.tasks.create(title: 'Broken task');
    await _pumpTasks(
      tester,
      errorEnv,
      extraOverrides: [
        taskRepositoryProvider.overrideWithValue(
          _ThrowingTaskRepository(errorEnv.tasks),
        ),
      ],
    );
    await tester.tap(find.text('Broken task'));
    await tester.pumpAndSettle();
    expect(find.text('Task unavailable'), findsOneWidget);
    expect(find.text('Could not load this task.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Back to tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Broken task'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits 320px at 200% text and caps list and form widths', (
    tester,
  ) async {
    final env = await _createEnv();
    final work = await env.createCategory('Work');
    await env.tasks.create(
      title: 'Review the quarterly budget and call the clinic before noon',
      notes: 'Bring the printed statements and receipts for every category',
      dueDate: env.today.addDays(-1),
      priority: Priority.high,
      categoryId: work.id,
    );
    await env.tasks.create(
      title: 'Renew the insurance policy before the deadline',
      dueDate: env.today,
    );

    await _pumpTasks(tester, env, size: const Size(320, 640), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.byType(Card), findsNothing);
    final checkbox = find.byType(Checkbox).first;
    expect(tester.getSize(checkbox), const Size(48, 48));
    final focusButton = find.ancestor(
      of: find.byIcon(Icons.center_focus_strong),
      matching: find.byType(IconButton),
    );
    final focusSize = tester.getSize(focusButton.first);
    expect(focusSize.width, greaterThanOrEqualTo(48));
    expect(focusSize.height, greaterThanOrEqualTo(48));
    final addButton = find.ancestor(
      of: find.byIcon(Icons.add),
      matching: find.byType(IconButton),
    );
    expect(tester.getSize(addButton).width, greaterThanOrEqualTo(48));

    await tester.tap(find.byTooltip('New task'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('New task'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save task'));
    expect(find.text('Save task'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await _tapVisible(
      tester,
      find.textContaining('Review the quarterly budget').first,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Edit task'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await _pumpTasks(tester, env, size: const Size(1024, 800));
    final listBody = tester.widget<ConstrainedBox>(
      find.byKey(const ValueKey<String>('lockin_page_content')),
    );
    expect(listBody.constraints.maxWidth, 720);
    await tester.tap(find.byTooltip('New task'));
    await tester.pumpAndSettle();
    final formBody = tester.widget<ConstrainedBox>(
      find.byKey(const ValueKey<String>('lockin_page_content')),
    );
    expect(formBody.constraints.maxWidth, 560);
    expect(tester.takeException(), isNull);
  });

  testWidgets('suppresses Tasks and form haptics when preference is disabled', (
    tester,
  ) async {
    final env = await _createEnv();
    final work = await env.createCategory('Work');
    await env.tasks.create(title: 'Alpha task', categoryId: work.id);
    final calls = _recordHaptics(tester);
    await _pumpTasks(tester, env, hapticsEnabled: false);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-all')),
    );
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-category-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey<String>('task-filter-category-${work.id}')),
    );
    await tester.pumpAndSettle();
    await _chooseSort(tester, 'Priority');
    await _tapVisible(tester, find.byType(Checkbox));
    await tester.tap(find.byTooltip('New task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Quiet task');
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Today'));
    await _tapVisible(tester, find.widgetWithText(FilledButton, 'Save task'));
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Quiet task'), findsNothing);
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-category-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('task-filter-category-all')),
    );
    await tester.pumpAndSettle();
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-open')),
    );
    expect(find.text('Quiet task'), findsOneWidget);
    expect(calls, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('emits single haptics for Tasks list interactions', (
    tester,
  ) async {
    final env = await _createEnv();
    final work = await env.createCategory('Work');
    await env.tasks.create(
      title: 'Alpha task',
      dueDate: env.today,
      categoryId: work.id,
    );
    final calls = _recordHaptics(tester);
    await _pumpTasks(tester, env);
    expect(calls, isEmpty);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-all')),
    );
    expect(calls, ['HapticFeedbackType.selectionClick']);
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-all')),
    );
    expect(calls, hasLength(1));

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-category-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey<String>('task-filter-category-${work.id}')),
    );
    await tester.pumpAndSettle();
    expect(calls, hasLength(2));
    expect(calls.last, 'HapticFeedbackType.selectionClick');
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('task-filter-category-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('task-filter-category-all')),
    );
    await tester.pumpAndSettle();
    expect(calls, hasLength(3));

    await tester.tap(find.byTooltip('Sort tasks'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(3));
    await tester.tap(find.text('Priority'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(4));
    expect(calls.last, 'HapticFeedbackType.selectionClick');
    await tester.tap(find.byTooltip('Sort tasks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Priority'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(4));

    await _tapVisible(tester, find.byType(Checkbox));
    expect(calls, hasLength(5));
    expect(calls.last, 'HapticFeedbackType.mediumImpact');
    await _tapVisible(tester, find.byType(Checkbox));
    expect(calls, hasLength(6));
    expect(calls.last, 'HapticFeedbackType.selectionClick');

    await tester.tap(find.byTooltip('New task'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(7));
    expect(calls.last, 'HapticFeedbackType.lightImpact');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(8));
    expect(calls.last, 'HapticFeedbackType.lightImpact');

    await tester.tap(find.text('Alpha task'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(9));
    expect(calls.last, 'HapticFeedbackType.lightImpact');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(10));

    await tester.tap(find.byTooltip('Focus on Alpha task'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(11));
    expect(calls.last, 'HapticFeedbackType.lightImpact');
    expect(find.text('Focus destination'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'surfaces a reminder scheduling failure inline and keeps the form open',
    (tester) async {
      final env = await _createEnv();
      final draft = await env.tasks.create(
        title: 'Pay rent',
        dueDate: env.today,
      );
      final reminders = _FakeReminderRepository(
        commitmentId: draft.id,
        scheduledAt: env.clock.now().add(const Duration(hours: 2)),
        saveError: const ValidationException('Reminder schedule failed.'),
      );
      await _pumpTasks(
        tester,
        env,
        extraOverrides: [
          reminderRepositoryProvider.overrideWithValue(reminders),
        ],
      );

      await tester.tap(find.text('Pay rent'));
      await tester.pumpAndSettle();
      expect(find.text('Edit task'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Pay rent early');
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.text('Save task'));
      await tester.pumpAndSettle();

      expect(find.text('Edit task'), findsOneWidget);
      expect(
        find.text(
          'Task saved, but the reminder failed: Reminder schedule failed.',
        ),
        findsOneWidget,
      );
      expect(reminders.saveCalls, 1);
      expect(
        (await env.tasks.getById(draft.id))?.commitment.title,
        'Pay rent early',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows inline time validation for a past task reminder', (
    tester,
  ) async {
    final env = await _createEnv();
    final draft = await env.tasks.create(
      title: 'Send invoice',
      dueDate: env.today,
    );
    final reminders = _FakeReminderRepository(
      commitmentId: draft.id,
      scheduledAt: env.clock.now().subtract(const Duration(minutes: 5)),
    );
    await _pumpTasks(
      tester,
      env,
      extraOverrides: [reminderRepositoryProvider.overrideWithValue(reminders)],
    );

    await tester.tap(find.text('Send invoice'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Save task'));
    await tester.pumpAndSettle();

    expect(find.text('Edit task'), findsOneWidget);
    expect(find.text('Choose a reminder time in the future.'), findsWidgets);
    expect(reminders.saveCalls, 0);
    expect(tester.takeException(), isNull);
  });
}

Finder _rowFor(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(TaskTile));

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _chooseSort(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Sort tasks'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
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
    required this.tasks,
    required this.categories,
  });

  final AppDatabase database;
  final _MutableClock clock;
  final DriftTaskRepository tasks;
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
  final clock = _MutableClock(DateTime.utc(2026, 12, 22, 9));
  return _Env(
    database: database,
    clock: clock,
    tasks: DriftTaskRepository(database, clock),
    categories: DriftCategoryRepository(database, clock),
  );
}

Future<GoRouter> _pumpTasks(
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
    initialLocation: '/tasks',
    routes: [
      GoRoute(path: '/tasks', builder: (context, state) => const TasksScreen()),
      GoRoute(
        path: '/tasks/new',
        builder: (context, state) => const TaskFormScreen(),
      ),
      GoRoute(
        path: '/tasks/:id',
        builder: (context, state) =>
            TaskFormScreen(taskId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/focus',
        builder: (context, state) => const _Destination('Focus destination'),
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

class _FakeReminderRepository implements ReminderRepository {
  _FakeReminderRepository({
    required this.commitmentId,
    required this.scheduledAt,
    this.saveError,
  });

  final String commitmentId;
  final DateTime scheduledAt;
  final Exception? saveError;
  int saveCalls = 0;

  @override
  Future<Reminder?> getForCommitment(String id) async => id == commitmentId
      ? Reminder(
          id: 'reminder-1',
          commitmentId: id,
          type: ReminderType.oneTime,
          enabled: true,
          scheduledAt: scheduledAt,
        )
      : null;

  @override
  Future<Reminder> saveTaskReminder(String taskId, DateTime scheduledAt) async {
    saveCalls++;
    final error = saveError;
    if (error != null) throw error;
    return Reminder(
      id: 'reminder-1',
      commitmentId: taskId,
      type: ReminderType.oneTime,
      enabled: true,
      scheduledAt: scheduledAt,
    );
  }

  @override
  Future<void> disable(String commitmentId) async {}

  @override
  Future<bool> hasEnabledReminders() async => true;

  @override
  Future<void> refreshForCommitment(String commitmentId) async {}

  @override
  Future<void> remove(String commitmentId) async {}

  @override
  Future<void> restoreAll() async {}

  @override
  Future<Reminder> saveHabitReminder(String habitId, int hour, int minute) =>
      throw UnimplementedError();
}

class _GatedTaskRepository implements TaskRepository {
  _GatedTaskRepository(this.delegate, this.gate);

  final TaskRepository delegate;
  final Completer<void> gate;

  @override
  Stream<List<TaskItem>> watchTasks(TaskQuery query) =>
      delegate.watchTasks(query);
  @override
  Stream<List<TaskItem>> watchOpenTasksDueOnOrBefore(CalendarDate date) =>
      delegate.watchOpenTasksDueOnOrBefore(date);
  @override
  Future<TaskItem?> getById(String id) async {
    await gate.future;
    return delegate.getById(id);
  }

  @override
  Future<Commitment> create({
    required String title,
    String? notes,
    CalendarDate? dueDate,
    Priority priority = Priority.none,
    String? categoryId,
    int? plannedStartMinutes,
    int? plannedDurationMinutes,
  }) => delegate.create(
    title: title,
    notes: notes,
    dueDate: dueDate,
    priority: priority,
    categoryId: categoryId,
    plannedStartMinutes: plannedStartMinutes,
    plannedDurationMinutes: plannedDurationMinutes,
  );
  @override
  Future<Commitment> update(Commitment updated) => delegate.update(updated);
  @override
  Future<void> setCompleted(String taskId, bool completed) =>
      delegate.setCompleted(taskId, completed);
  @override
  Future<void> archive(String taskId) => delegate.archive(taskId);
  @override
  Future<void> delete(String taskId) => delegate.delete(taskId);
}

class _ThrowingTaskRepository implements TaskRepository {
  _ThrowingTaskRepository(this.delegate);

  final TaskRepository delegate;

  @override
  Stream<List<TaskItem>> watchTasks(TaskQuery query) =>
      delegate.watchTasks(query);
  @override
  Stream<List<TaskItem>> watchOpenTasksDueOnOrBefore(CalendarDate date) =>
      delegate.watchOpenTasksDueOnOrBefore(date);
  @override
  Future<TaskItem?> getById(String id) async => throw StateError('broken');
  @override
  Future<Commitment> create({
    required String title,
    String? notes,
    CalendarDate? dueDate,
    Priority priority = Priority.none,
    String? categoryId,
    int? plannedStartMinutes,
    int? plannedDurationMinutes,
  }) => delegate.create(
    title: title,
    notes: notes,
    dueDate: dueDate,
    priority: priority,
    categoryId: categoryId,
    plannedStartMinutes: plannedStartMinutes,
    plannedDurationMinutes: plannedDurationMinutes,
  );
  @override
  Future<Commitment> update(Commitment updated) => delegate.update(updated);
  @override
  Future<void> setCompleted(String taskId, bool completed) =>
      delegate.setCompleted(taskId, completed);
  @override
  Future<void> archive(String taskId) => delegate.archive(taskId);
  @override
  Future<void> delete(String taskId) => delegate.delete(taskId);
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
