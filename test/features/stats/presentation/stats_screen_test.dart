// Widget tests for the Quiet Ledger Statistics screen and charts.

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
import 'package:lockin/core/theme/lockin_dimensions.dart';
import 'package:lockin/core/theme/lockin_layout.dart';
import 'package:lockin/core/theme/lockin_spacing.dart';
import 'package:lockin/core/widgets/lockin_components.dart';
import 'package:lockin/core/widgets/lockin_motion.dart';
import 'package:lockin/core/widgets/lockin_page.dart';
import 'package:lockin/features/focus/application/focus_providers.dart';
import 'package:lockin/features/focus/domain/focus_session.dart';
import 'package:lockin/features/habits/data/drift_habit_repository.dart';
import 'package:lockin/features/stats/application/stats_providers.dart';
import 'package:lockin/features/stats/domain/stats_period.dart';
import 'package:lockin/features/stats/domain/stats_snapshot.dart';
import 'package:lockin/features/stats/presentation/stats_screen.dart';
import 'package:lockin/features/tasks/data/drift_task_repository.dart';

void main() {
  testWidgets(
    'renders header, metrics, charts, heatmap, and rows in both themes',
    (tester) async {
      final env = await _createEnv();
      final doneTask = await env.tasks.create(
        title: 'Write report',
        dueDate: env.today,
      );
      await env.completions.record(commitmentId: doneTask.id, date: env.today);
      await env.completions.record(
        commitmentId: doneTask.id,
        date: env.today.addDays(-364),
      );
      await env.tasks.create(title: 'Pay bill', dueDate: env.today.addDays(-1));
      await env.tasks.create(
        title: 'Plan sprint',
        dueDate: env.today.addDays(3),
      );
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

      for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        final colors = theme.extension<LockinColors>()!;
        await _pumpStats(tester, env, theme: theme);

        final pageTitle = tester.widget<Text>(find.text('Stats'));
        expect(pageTitle.style?.color, colors.ink);
        expect(pageTitle.style?.fontFamily, 'Newsreader');
        expect(pageTitle.style?.fontSize, 32);
        expect(find.text('Performance analytics'), findsNothing);
        expect(find.byType(Card), findsNothing);
        expect(find.byType(LockinPanel), findsNothing);
        expect(find.byType(FloatingActionButton), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration! as BoxDecoration).gradient != null,
          ),
          findsNothing,
        );

        final page = tester.widget<LockinPage>(find.byType(LockinPage));
        expect(page.contentWidth, LockinPageContentWidth.data);
        expect(page.bottomClearance, LockinPageBottomClearance.navigation);

        final selector = tester.widget<SegmentedButton<StatsPeriod>>(
          find.byKey(const ValueKey<String>('stats-period-selector')),
        );
        expect(selector.selected, {StatsPeriod.thisWeek});
        expect(selector.showSelectedIcon, isFalse);
        final scroll = tester.widget<SingleChildScrollView>(
          find.byKey(const ValueKey<String>('stats-period-scroll')),
        );
        expect(scroll.scrollDirection, Axis.horizontal);
        final rangeText = tester.widget<Text>(
          find.byKey(const ValueKey<String>('stats-date-range')),
        );
        expect(rangeText.data, '2026-12-21 – 2026-12-22');
        expect(rangeText.style?.color, colors.inkSecondary);
        expect(rangeText.style?.fontSize, 13);

        final grid = tester.widget<Table>(
          find.byKey(const ValueKey<String>('stats-overview-grid')),
        );
        expect(grid.children, hasLength(3));
        expect(grid.children.every((row) => row.children.length == 2), isTrue);
        expect(grid.border?.top.color, colors.border);
        expect(grid.border?.verticalInside.width, LockinSpacing.hairline);
        expect(
          tester
              .getSize(
                find
                    .ancestor(
                      of: find.text('Tasks completed'),
                      matching: find.byType(ConstrainedBox),
                    )
                    .first,
              )
              .height,
          greaterThanOrEqualTo(88),
        );
        expect(find.text('Tasks completed'), findsOneWidget);
        expect(find.text('Habit completions'), findsOneWidget);
        expect(find.text('Overall completion'), findsOneWidget);
        expect(find.text('Current activity streak'), findsOneWidget);
        expect(find.text('Habit streak'), findsOneWidget);
        expect(find.text('Task completion'), findsOneWidget);
        expect(find.text('67%'), findsOneWidget);
        expect(find.text('50%'), findsOneWidget);
        expect(find.text('1 days'), findsNWidgets(2));
        expect(find.text('Best in 12 months: 1 days'), findsOneWidget);
        expect(find.text('Best 1 days'), findsOneWidget);
        final valueText = tester.widget<Text>(find.text('67%'));
        expect(valueText.style?.color, colors.ink);
        expect(valueText.style?.fontFamily, 'Archivo');
        expect(valueText.style?.fontSize, 24);
        final labelText = tester.widget<Text>(find.text('Overall completion'));
        expect(labelText.style?.color, colors.inkSecondary);
        expect(labelText.style?.fontSize, 13);
        final detailText = tester.widget<Text>(
          find.text('Best in 12 months: 1 days'),
        );
        expect(detailText.style?.color, colors.inkSecondary);
        expect(detailText.style?.fontSize, 13);

        expect(find.textContaining('Level 1'), findsOneWidget);
        expect(find.textContaining('XP earned'), findsOneWidget);
        expect(find.textContaining('achievements unlocked'), findsOneWidget);
        final gameBar = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(gameBar.minHeight, LockinSpacing.indicatorHeight);
        expect(gameBar.color, colors.ink);
        expect(gameBar.backgroundColor, colors.surfaceMuted);
        expect(gameBar.value, greaterThan(0));
        expect(gameBar.value, lessThanOrEqualTo(1));

        expect(find.text('Focus trend'), findsNothing);

        expect(find.text('Observations'), findsOneWidget);
        expect(find.text('Deterministic insights'), findsNothing);
        expect(find.text('Review overdue tasks'), findsOneWidget);
        expect(
          find.text('1 active task are past their due date.'),
          findsOneWidget,
        );
        expect(find.text('Prepare approaching deadlines'), findsOneWidget);
        expect(
          find.text('2 tasks are due within the next 7 days.'),
          findsOneWidget,
        );
        final overdueIcon = tester.widget<Icon>(
          find.byIcon(Icons.warning_amber_outlined),
        );
        expect(overdueIcon.color, colors.danger);
        expect(overdueIcon.size, LockinDimensions.iconControl);
        final approachingIcon = tester.widget<Icon>(
          find.byIcon(Icons.schedule_outlined),
        );
        expect(approachingIcon.color, colors.warning);
        final observationsBlock = tester.widget<ConstrainedBox>(
          find.byKey(const ValueKey<String>('stats-observations-block')),
        );
        expect(
          observationsBlock.constraints.maxWidth,
          LockinLayout.readingMaxWidth,
        );

        expect(find.text('Task progress'), findsOneWidget);
        expect(find.text('Completed'), findsOneWidget);
        expect(
          find.text('1 active tasks due in this period remain incomplete'),
          findsOneWidget,
        );
        expect(find.text('Habit consistency'), findsNWidgets(2));
        expect(
          find.text(
            '1 fully completed habit days. Only scheduled days count toward consistency.',
          ),
          findsOneWidget,
        );
        final progressValue = tester.widget<Text>(find.text('100%'));
        expect(progressValue.style?.color, colors.ink);
        expect(progressValue.style?.fontFamily, 'Archivo');
        expect(progressValue.style?.fontSize, 40);

        expect(
          find.text('Task completions over the last 2 days: 1 total.'),
          findsOneWidget,
        );
        expect(
          find.text('Completed habit days over the last 2 days: 1 total.'),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(_tooltip('2026-12-22: 1 tasks')),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(_tooltip('2026-12-21: 0 tasks')),
          findsOneWidget,
        );
        final bars = find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).color ==
                  colors.chartPrimary,
        );
        expect(bars, findsNWidgets(4));
        final bar = tester.widget<Container>(bars.first);
        final barDecoration = bar.decoration! as BoxDecoration;
        expect(
          barDecoration.borderRadius,
          const BorderRadius.vertical(top: Radius.circular(2)),
        );

        expect(find.text('Activity over the last 12 months'), findsOneWidget);
        final heatmapSummary = tester.widget<Text>(
          find.byKey(const ValueKey<String>('stats-heatmap-summary')),
        );
        expect(heatmapSummary.data, '2 active days in the last 12 months');
        expect(heatmapSummary.style?.color, colors.inkSecondary);
        final heatmapScroll = tester.widget<SingleChildScrollView>(
          find.byKey(const ValueKey<String>('stats-heatmap-scroll')),
        );
        expect(heatmapScroll.scrollDirection, Axis.horizontal);
        expect(heatmapScroll.padding, const EdgeInsets.only(bottom: 8));
        final todayCell = find.byKey(
          const ValueKey<String>('stats-heat-cell-2026-12-22'),
        );
        expect(todayCell, findsOneWidget);
        final cellContainer = tester.widget<Container>(
          find
              .descendant(of: todayCell, matching: find.byType(Container))
              .first,
        );
        final cellDecoration = cellContainer.decoration! as BoxDecoration;
        expect(cellDecoration.color, colors.dataViz[2]);
        expect(cellDecoration.borderRadius, BorderRadius.circular(2));
        expect(
          find.byKey(const ValueKey<String>('stats-heat-cell-2026-12-23')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey<String>('stats-heat-cell-2025-12-22')),
          findsNothing,
        );
        expect(find.text('Less'), findsOneWidget);
        expect(find.text('More'), findsOneWidget);
        for (final swatchColor in colors.dataViz) {
          if (swatchColor == colors.dataViz[2]) continue;
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is Container &&
                  widget.decoration is BoxDecoration &&
                  (widget.decoration! as BoxDecoration).color == swatchColor,
            ),
            findsWidgets,
          );
        }

        expect(find.text('Planning'), findsOneWidget);
        expect(find.text('Smart Calendar'), findsOneWidget);
        expect(
          find.text('Plan tasks and habits across month, week, and day views.'),
          findsOneWidget,
        );
        expect(find.text('Weekly review'), findsOneWidget);
        expect(
          find.text('Review your week and set priorities for the next one.'),
          findsOneWidget,
        );
        final calendarRow = find.byKey(
          const ValueKey<String>('stats-nav-calendar'),
        );
        final weeklyRow = find.byKey(
          const ValueKey<String>('stats-nav-weekly-review'),
        );
        expect(tester.getSize(calendarRow).height, greaterThanOrEqualTo(72));
        expect(tester.getSize(weeklyRow).height, greaterThanOrEqualTo(72));
        expect(find.byType(Card), findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('switches periods, updates ranges, and redraws period metrics', (
    tester,
  ) async {
    final env = await _createEnv();
    final oldTask = await env.tasks.create(title: 'Old task');
    await env.completions.record(
      commitmentId: oldTask.id,
      date: env.today.addDays(-3),
    );
    final calls = _recordHaptics(tester);
    await _pumpStats(tester, env);
    expect(calls, isEmpty);

    expect(find.text('No activity in this period.'), findsNWidgets(2));

    await _tapVisible(tester, find.text('Month'));
    expect(
      tester
          .widget<SegmentedButton<StatsPeriod>>(
            find.byKey(const ValueKey<String>('stats-period-selector')),
          )
          .selected,
      {StatsPeriod.thisMonth},
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey<String>('stats-date-range')))
          .data,
      '2026-12-01 – 2026-12-22',
    );
    expect(find.text('100%'), findsNWidgets(2));
    expect(find.text('No activity in this period.'), findsOneWidget);
    expect(
      find.text('Task completions over the last 7 days: 1 total.'),
      findsOneWidget,
    );
    expect(calls, ['HapticFeedbackType.selectionClick']);

    await _tapVisible(tester, find.text('30 days'));
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey<String>('stats-date-range')))
          .data,
      '2026-11-23 – 2026-12-22',
    );
    expect(
      tester
          .widget<SegmentedButton<StatsPeriod>>(
            find.byKey(const ValueKey<String>('stats-period-selector')),
          )
          .selected,
      {StatsPeriod.last30Days},
    );
    expect(calls, hasLength(2));

    await _tapVisible(tester, find.text('Year'));
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey<String>('stats-date-range')))
          .data,
      '2026-01-01 – 2026-12-22',
    );
    expect(
      tester
          .widget<SegmentedButton<StatsPeriod>>(
            find.byKey(const ValueKey<String>('stats-period-selector')),
          )
          .selected,
      {StatsPeriod.thisYear},
    );
    expect(calls, hasLength(3));

    await _tapVisible(tester, find.text('Year'));
    expect(calls, hasLength(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'renders the Focus trend and comparison from completed sessions',
    (tester) async {
      final env = await _createEnv();
      final now = env.clock.now();
      final sessions = [
        FocusSession(
          id: 'focus-this-week',
          status: FocusSessionStatus.completed,
          plannedDurationSeconds: 1200,
          elapsedSeconds: 1200,
          createdAt: now.subtract(const Duration(days: 1)),
          completedAt: now.subtract(const Duration(days: 1)),
        ),
        FocusSession(
          id: 'focus-last-week',
          status: FocusSessionStatus.completed,
          plannedDurationSeconds: 600,
          elapsedSeconds: 600,
          createdAt: now.subtract(const Duration(days: 8)),
          completedAt: now.subtract(const Duration(days: 8)),
        ),
      ];
      await _pumpStats(
        tester,
        env,
        extraOverrides: [
          focusHistoryProvider.overrideWith((ref) => Stream.value(sessions)),
        ],
      );

      expect(find.text('Focus trend'), findsOneWidget);
      expect(
        find.text(
          'Your focus time increased 100% compared with the previous 7-day period.',
        ),
        findsOneWidget,
      );
      final focusBlock = tester.widget<ConstrainedBox>(
        find.byKey(const ValueKey<String>('stats-focus-block')),
      );
      expect(focusBlock.constraints.maxWidth, LockinLayout.readingMaxWidth);
      expect(
        find.text('Focus minutes over the last 7 days: 20 total.'),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(_tooltip('20 focus minutes')),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(_tooltip('0 focus minutes')),
        findsNWidgets(6),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows skeleton loading state', (tester) async {
    final env = await _createEnv();
    await _pumpStats(
      tester,
      env,
      extraOverrides: [
        statsSnapshotProvider.overrideWith(
          (ref) => const AsyncValue<StatsSnapshot>.loading(),
        ),
      ],
    );
    expect(find.text('Stats'), findsOneWidget);
    expect(find.byType(LockinSkeleton), findsWidgets);
    expect(find.byType(LockinEmptyState), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byType(Card), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows error state and retries with haptics', (tester) async {
    final env = await _createEnv();
    var attempts = 0;
    final calls = _recordHaptics(tester);
    await _pumpStats(
      tester,
      env,
      extraOverrides: [
        statsSnapshotProvider.overrideWith((ref) {
          attempts++;
          if (attempts == 1) {
            return AsyncValue<StatsSnapshot>.error(
              StateError('stats failed'),
              StackTrace.current,
            );
          }
          return const AsyncValue<StatsSnapshot>.data(_emptySnapshot);
        }),
      ],
    );
    expect(attempts, 1);
    expect(find.byType(LockinEmptyState), findsOneWidget);
    expect(find.text('Statistics could not load'), findsOneWidget);
    expect(find.text('Try loading your statistics again.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
    expect(calls, isEmpty);

    await _tapVisible(tester, find.widgetWithText(FilledButton, 'Retry'));
    expect(attempts, greaterThan(1));
    expect(find.byType(LockinEmptyState), findsNothing);
    expect(find.text('Statistics could not load'), findsNothing);
    expect(find.text('Tasks completed'), findsOneWidget);
    expect(calls, ['HapticFeedbackType.selectionClick']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows zero metrics, empty charts, and baseline observation', (
    tester,
  ) async {
    final env = await _createEnv();
    await _pumpStats(tester, env);

    expect(find.text('Tasks completed'), findsOneWidget);
    expect(find.text('0 active days in the last 12 months'), findsOneWidget);
    expect(find.text('No activity in this period.'), findsNWidgets(2));
    expect(find.text('Build a reliable baseline'), findsOneWidget);
    expect(
      find.text(
        'Complete tasks, habits, or Focus sessions to unlock more observations.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Level 1 · 0 XP earned · 0 achievements unlocked'),
      findsOneWidget,
    );
    final gameBar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(gameBar.value, 0);
    expect(find.byType(LockinEmptyState), findsNothing);
    expect(find.text('Smart Calendar'), findsOneWidget);
    expect(find.text('Weekly review'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('records preference-aware haptics for period and heatmap cells', (
    tester,
  ) async {
    final env = await _createEnv();
    final task = await env.tasks.create(title: 'Older task');
    final heatDate = env.today.addDays(-364);
    await env.completions.record(commitmentId: task.id, date: heatDate);
    final calls = _recordHaptics(tester);
    await _pumpStats(tester, env);
    expect(calls, isEmpty);

    await _tapVisible(tester, find.text('Month'));
    expect(calls, ['HapticFeedbackType.selectionClick']);

    final cell = find.byKey(
      ValueKey<String>('stats-heat-cell-${heatDate.format()}'),
    );
    expect(cell, findsOneWidget);
    await _tapVisible(tester, cell);
    expect(calls, hasLength(2));
    expect(calls.last, 'HapticFeedbackType.selectionClick');
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.text('${heatDate.format()} · 1 completed activities'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens Smart Calendar and Weekly review with haptics', (
    tester,
  ) async {
    final env = await _createEnv();
    final calls = _recordHaptics(tester);
    final router = await _pumpStats(tester, env);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('stats-nav-calendar')),
    );
    expect(find.text('Calendar destination'), findsOneWidget);
    expect(calls, ['HapticFeedbackType.lightImpact']);

    router.go('/stats');
    await tester.pumpAndSettle();
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('stats-nav-weekly-review')),
    );
    expect(find.text('Weekly review destination'), findsOneWidget);
    expect(calls, [
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.lightImpact',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('suppresses Statistics haptics when preference is disabled', (
    tester,
  ) async {
    final env = await _createEnv();
    final task = await env.tasks.create(title: 'Older task');
    final heatDate = env.today.addDays(-364);
    await env.completions.record(commitmentId: task.id, date: heatDate);
    final calls = _recordHaptics(tester);
    final router = await _pumpStats(tester, env, hapticsEnabled: false);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('stats-nav-calendar')),
    );
    expect(find.text('Calendar destination'), findsOneWidget);
    router.go('/stats');
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Month'));
    await _tapVisible(
      tester,
      find.byKey(ValueKey<String>('stats-heat-cell-${heatDate.format()}')),
    );
    expect(
      find.text('${heatDate.format()} · 1 completed activities'),
      findsOneWidget,
    );
    expect(calls, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits 320px at 200% text and adapts grid columns to width', (
    tester,
  ) async {
    final env = await _createEnv();
    final task = await env.tasks.create(
      title: 'Write report',
      dueDate: env.today,
    );
    await env.completions.record(commitmentId: task.id, date: env.today);
    final habit = await env.habits.create(
      title: 'Read',
      startDate: env.today,
      recurrence: Recurrence.daily(),
    );
    await env.habits.recordCompletion(
      habitId: habit.id,
      date: env.today,
      count: 1,
    );
    await env.tasks.create(
      title: 'Overdue task with a long title that wraps cleanly',
      dueDate: env.today.addDays(-1),
    );

    await _pumpStats(
      tester,
      env,
      size: const Size(320, 640),
      textScale: 2,
      disableAnimations: true,
    );
    expect(find.text('Stats'), findsOneWidget);
    expect(find.byType(Card), findsNothing);
    final compactGrid = tester.widget<Table>(
      find.byKey(const ValueKey<String>('stats-overview-grid')),
    );
    expect(compactGrid.children, hasLength(6));
    expect(
      compactGrid.children.every((row) => row.children.length == 1),
      isTrue,
    );
    expect(
      tester
          .widget<SingleChildScrollView>(
            find.byKey(const ValueKey<String>('stats-period-scroll')),
          )
          .scrollDirection,
      Axis.horizontal,
    );
    expect(
      tester
          .widget<SingleChildScrollView>(
            find.byKey(const ValueKey<String>('stats-heatmap-scroll')),
          )
          .scrollDirection,
      Axis.horizontal,
    );
    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('stats-nav-weekly-review')),
    );
    expect(find.text('Weekly review destination'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _pumpStats(tester, env, size: const Size(800, 800), textScale: 1.5);
    final mediumGrid = tester.widget<Table>(
      find.byKey(const ValueKey<String>('stats-overview-grid')),
    );
    expect(mediumGrid.children, hasLength(3));
    expect(
      mediumGrid.children.every((row) => row.children.length == 2),
      isTrue,
    );
    expect(tester.takeException(), isNull);

    await _pumpStats(tester, env, size: const Size(1024, 800));
    final content = tester.widget<ConstrainedBox>(
      find.byKey(const ValueKey<String>('lockin_page_content')),
    );
    expect(content.constraints.maxWidth, LockinLayout.dataMaxWidth);
    expect(
      tester
          .getSize(find.byKey(const ValueKey<String>('lockin_page_content')))
          .width,
      LockinLayout.dataMaxWidth,
    );
    final expandedGrid = tester.widget<Table>(
      find.byKey(const ValueKey<String>('stats-overview-grid')),
    );
    expect(expandedGrid.children, hasLength(2));
    expect(
      expandedGrid.children.every((row) => row.children.length == 4),
      isTrue,
    );
    final observations = tester.widget<ConstrainedBox>(
      find.byKey(const ValueKey<String>('stats-observations-block')),
    );
    expect(observations.constraints.maxWidth, LockinLayout.readingMaxWidth);
    expect(tester.takeException(), isNull);
  });
}

class _Env {
  _Env({
    required this.database,
    required this.clock,
    required this.tasks,
    required this.habits,
    required this.completions,
  });

  final AppDatabase database;
  final _MutableClock clock;
  final DriftTaskRepository tasks;
  final DriftHabitRepository habits;
  final DriftCompletionRepository completions;
  final CalendarDate today = CalendarDate(2026, 12, 22);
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
    tasks: DriftTaskRepository(database, clock),
    habits: DriftHabitRepository(database, clock, completions),
    completions: completions,
  );
}

const StatsSnapshot _emptySnapshot = StatsSnapshot(
  tasksCompleted: 0,
  tasksIncomplete: 0,
  taskRate: 0,
  habitsCompleted: 0,
  habitsScheduled: 0,
  habitConsistency: 0,
  overallRate: 0,
  currentActivityStreak: 0,
  bestActivityStreak: 0,
  bestHabitCurrentStreak: 0,
  bestHabitStreak: 0,
  activityByDate: {},
  dailyTrend: [],
);

Future<GoRouter> _pumpStats(
  WidgetTester tester,
  _Env env, {
  ThemeData? theme,
  Size size = const Size(400, 800),
  double textScale = 1,
  bool hapticsEnabled = true,
  bool disableAnimations = false,
  List<Override> extraOverrides = const [],
}) async {
  SharedPreferences.setMockInitialValues({
    'lockin_haptics_enabled': hapticsEnabled,
  });
  final preferences = await SharedPreferences.getInstance();
  await tester.binding.setSurfaceSize(size);
  final router = GoRouter(
    initialLocation: '/stats',
    routes: [
      GoRoute(path: '/stats', builder: (context, state) => const StatsScreen()),
      GoRoute(
        path: '/calendar',
        builder: (context, state) => const _Destination('Calendar destination'),
      ),
      GoRoute(
        path: '/weekly-review',
        builder: (context, state) =>
            const _Destination('Weekly review destination'),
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
          disableAnimations: disableAnimations,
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

bool Function(Widget) _tooltip(String message) =>
    (widget) => widget is Tooltip && widget.message == message;

class _MutableClock implements Clock {
  _MutableClock(this.instant);

  DateTime instant;

  @override
  DateTime now() => instant;
}
