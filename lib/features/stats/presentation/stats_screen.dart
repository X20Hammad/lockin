// Statistics overview, seven-day trend, and twelve-month activity heatmap.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/enums.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_layout.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/utils/pluralize.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../../focus/application/focus_providers.dart';
import '../../focus/domain/focus_session.dart';
import '../../gamification/data/gamification_service.dart';
import '../../habits/application/habits_providers.dart';
import '../application/stats_providers.dart';
import '../domain/stats_period.dart';
import '../domain/stats_snapshot.dart';

/// Minimum height of one metric-grid cell from FOUNDATIONS.md section 4.6.
const double _metricCellMinHeight = 88;

/// Bar width in the Quiet Ledger statistics charts.
const double _chartBarWidth = 12;

/// Shared corner radius for chart bars, heatmap cells, and legend swatches.
const double _chartRadius = 2;

/// Minimum height of a flat Statistics navigation row.
const double _navigationRowMinHeight = 72;

/// Reactive task, habit, streak, and activity statistics.
class StatsScreen extends ConsumerWidget {
  /// Creates the Stats tab.
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(statsPeriodProvider);
    final range = ref.watch(statsDateRangeProvider);
    final today = ref.watch(todayProvider);
    final now = ref.watch(clockProvider).now().toLocal();
    final data = ref.watch(statsSnapshotProvider);
    final commitments = ref.watch(statsCommitmentsProvider);
    final focusHistory = ref.watch(focusHistoryProvider);
    final gamification = ref.watch(gamificationSnapshotProvider);
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;

    return LockinPage(
      contentWidth: LockinPageContentWidth.data,
      bottomClearance: LockinPageBottomClearance.navigation,
      header: const LockinPageHeader(title: 'Stats'),
      body: data.when(
        loading: () => const _StatsSkeleton(),
        error: (error, _) => LockinEmptyState(
          icon: Icons.error_outline,
          title: 'Statistics could not load',
          message: 'Try loading your statistics again.',
          actionLabel: 'Retry',
          onAction: () {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
            ref.invalidate(statsCommitmentsProvider);
            ref.invalidate(statsCompletionsProvider);
            ref.invalidate(activeHabitsProvider);
            ref.invalidate(statsSnapshotProvider);
          },
          danger: true,
        ),
        data: (snapshot) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PeriodControls(
              period: period,
              range: range,
              onSelected: (value) {
                if (value == period) return;
                lockinHaptic(
                  enabled: haptics,
                  kind: LockinHapticKind.selection,
                );
                ref.read(statsPeriodProvider.notifier).select(value);
              },
            ),
            const SizedBox(height: LockinSpacing.space6),
            _OverviewGrid(snapshot: snapshot),
            gamification.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (game) => Padding(
                padding: const EdgeInsets.only(top: LockinSpacing.space4),
                child: _GamificationMetadata(
                  level: game.level.level,
                  totalXp: game.level.totalXp,
                  progress: game.level.progress,
                  unlocked: game.achievements
                      .where((item) => item.isUnlocked)
                      .length,
                ),
              ),
            ),
            focusHistory.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (sessions) => _FocusInsight(sessions: sessions, now: now),
            ),
            commitments.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (items) => _ObservationSection(
                snapshot: snapshot,
                commitments: items,
                today: today,
              ),
            ),
            const LockinSectionHeading(title: 'Task progress'),
            _MetricSummary(
              metric: _MetricData(
                label: 'Completed',
                value: '${snapshot.tasksCompleted}',
                detail:
                    '${snapshot.tasksIncomplete} active ${pluralize(snapshot.tasksIncomplete, 'task')} due in this period ${snapshot.tasksIncomplete == 1 ? 'remains' : 'remain'} incomplete',
              ),
            ),
            _Trend(snapshot: snapshot, habits: false),
            const LockinSectionHeading(title: 'Habit consistency'),
            _MetricSummary(
              metric: _MetricData(
                label: 'Habit consistency',
                value: '${snapshot.habitConsistency.toStringAsFixed(0)}%',
                detail:
                    '${snapshot.habitsCompleted} fully completed habit ${pluralize(snapshot.habitsCompleted, 'day')}. Only scheduled days count toward consistency.',
              ),
            ),
            _Trend(snapshot: snapshot, habits: true),
            const LockinSectionHeading(
              title: 'Activity over the last 12 months',
            ),
            _ActivityHeatmap(
              activity: snapshot.activityByDate,
              today: today,
              haptics: haptics,
            ),
            const LockinSectionHeading(title: 'Planning'),
            _PlanningRows(haptics: haptics),
          ],
        ),
      ),
    );
  }
}

class _PeriodControls extends StatelessWidget {
  const _PeriodControls({
    required this.period,
    required this.range,
    required this.onSelected,
  });

  final StatsPeriod period;
  final StatsDateRange range;
  final ValueChanged<StatsPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          key: const ValueKey<String>('stats-period-scroll'),
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: LockinDimensions.touchTarget,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<StatsPeriod>(
                  key: const ValueKey<String>('stats-period-selector'),
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: StatsPeriod.thisWeek,
                      label: Text('Week'),
                    ),
                    ButtonSegment(
                      value: StatsPeriod.thisMonth,
                      label: Text('Month'),
                    ),
                    ButtonSegment(
                      value: StatsPeriod.last30Days,
                      label: Text('30 days'),
                    ),
                    ButtonSegment(
                      value: StatsPeriod.thisYear,
                      label: Text('Year'),
                    ),
                  ],
                  selected: {period},
                  onSelectionChanged: (value) {
                    if (value.isEmpty) return;
                    onSelected(value.first);
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: LockinSpacing.space2),
        Text(
          '${range.from.format()} – ${range.to.format()}',
          key: const ValueKey<String>('stats-date-range'),
          style: typography.bodyS.copyWith(color: colors.inkSecondary),
        ),
      ],
    );
  }
}

final class _MetricData {
  const _MetricData({required this.label, required this.value, this.detail});

  final String label;
  final String value;
  final String? detail;
}

String _metricSemantics(_MetricData metric) =>
    '${metric.label}: ${metric.value}'
    '${metric.detail == null ? '' : '. ${metric.detail}'}';

class _OverviewGrid extends StatelessWidget {
  const _OverviewGrid({required this.snapshot});

  final StatsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final windowClass = LockinLayout.of(context).windowClass;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final largeText = textScale >= 1.5;
    final columns = largeText
        ? (windowClass == LockinWindowClass.compact ? 1 : 2)
        : (windowClass == LockinWindowClass.expanded ? 4 : 2);
    final metrics = <_MetricData>[
      _MetricData(
        label: 'Tasks completed',
        value: '${snapshot.tasksCompleted}',
      ),
      _MetricData(
        label: 'Habit completions',
        value: '${snapshot.habitsCompleted}',
      ),
      _MetricData(
        label: 'Overall completion',
        value: '${snapshot.overallRate.toStringAsFixed(0)}%',
      ),
      _MetricData(
        label: 'Current activity streak',
        value: _streakLength(snapshot.currentActivityStreak),
        detail:
            'Best in 12 months: ${_streakLength(snapshot.bestActivityStreak)}',
      ),
      _MetricData(
        label: 'Habit streak',
        value:
            '${snapshot.bestHabitCurrentStreak} ${pluralize(snapshot.bestHabitCurrentStreak, 'day')}',
        detail:
            'Best ${snapshot.bestHabitStreak} ${pluralize(snapshot.bestHabitStreak, 'day')}',
      ),
      _MetricData(
        label: 'Task completion',
        value: '${snapshot.taskRate.toStringAsFixed(0)}%',
      ),
    ];
    final rows = <TableRow>[];
    for (var start = 0; start < metrics.length; start += columns) {
      rows.add(
        TableRow(
          children: [
            for (var offset = 0; offset < columns; offset++)
              if (start + offset < metrics.length)
                _OverviewCell(metric: metrics[start + offset])
              else
                const SizedBox(height: _metricCellMinHeight),
          ],
        ),
      );
    }
    return Table(
      key: const ValueKey<String>('stats-overview-grid'),
      columnWidths: {
        for (var column = 0; column < columns; column++)
          column: const FlexColumnWidth(),
      },
      border: TableBorder(
        top: BorderSide(color: colors.border, width: LockinSpacing.hairline),
        bottom: BorderSide(color: colors.border, width: LockinSpacing.hairline),
        horizontalInside: BorderSide(
          color: colors.border,
          width: LockinSpacing.hairline,
        ),
        verticalInside: BorderSide(
          color: colors.border,
          width: LockinSpacing.hairline,
        ),
      ),
      children: rows,
    );
  }
}

class _OverviewCell extends StatelessWidget {
  const _OverviewCell({required this.metric});

  final _MetricData metric;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _metricCellMinHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: LockinSpacing.space3,
          vertical: LockinSpacing.space3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: _metricSemantics(metric),
              child: ExcludeSemantics(child: _MetricText(metric: metric)),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricSummary extends StatelessWidget {
  const _MetricSummary({required this.metric});

  final _MetricData metric;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: LockinSpacing.space4),
      child: Semantics(
        label: _metricSemantics(metric),
        child: ExcludeSemantics(
          child: _MetricText(metric: metric, large: true),
        ),
      ),
    );
  }
}

class _MetricText extends StatelessWidget {
  const _MetricText({required this.metric, this.large = false});

  final _MetricData metric;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          metric.value,
          style: (large ? typography.numericL : typography.numericM).copyWith(
            color: colors.ink,
          ),
        ),
        const SizedBox(height: LockinSpacing.space1),
        Text(
          metric.label,
          style: typography.bodyS.copyWith(color: colors.inkSecondary),
        ),
        if (metric.detail != null) ...[
          const SizedBox(height: LockinSpacing.space1),
          Text(
            metric.detail!,
            style: typography.bodyS.copyWith(color: colors.inkSecondary),
          ),
        ],
      ],
    );
  }
}

class _GamificationMetadata extends StatelessWidget {
  const _GamificationMetadata({
    required this.level,
    required this.totalXp,
    required this.progress,
    required this.unlocked,
  });

  final int level;
  final int totalXp;
  final double progress;
  final int unlocked;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final value = progress.isFinite ? progress.clamp(0.0, 1.0).toDouble() : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Level $level · $totalXp XP earned · $unlocked ${pluralize(unlocked, 'achievement')} unlocked',
          style: typography.bodyS.copyWith(color: colors.inkSecondary),
        ),
        const SizedBox(height: LockinSpacing.space2),
        Semantics(
          label: 'Level $level progress: ${(value * 100).round()}%',
          child: ExcludeSemantics(
            child: LinearProgressIndicator(
              value: value,
              minHeight: LockinSpacing.indicatorHeight,
              color: colors.ink,
              backgroundColor: colors.surfaceMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _FocusInsight extends StatelessWidget {
  const _FocusInsight({required this.sessions, required this.now});

  final List<FocusSession> sessions;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final completed = sessions
        .where(
          (session) =>
              session.status == FocusSessionStatus.completed &&
              session.completedAt != null,
        )
        .toList();
    if (completed.isEmpty) return const SizedBox.shrink();
    var thisWeek = 0;
    var lastWeek = 0;
    for (final session in completed) {
      final elapsed = session.elapsedSeconds;
      final completedAt = session.completedAt!.toUtc().toLocal();
      final age = now.difference(completedAt).inDays;
      if (age >= 0 && age < 7) {
        thisWeek += elapsed;
      } else if (age >= 7 && age < 14) {
        lastWeek += elapsed;
      }
    }
    final delta = lastWeek == 0
        ? null
        : ((thisWeek - lastWeek) * 100 / lastWeek).round();
    final detail = delta == null
        ? 'Focus minutes have been recorded recently.'
        : delta >= 0
        ? 'Your focus time increased $delta% compared with the previous 7-day period.'
        : 'Your focus time decreased ${delta.abs()}% compared with the previous 7-day period.';
    final dailyMinutes = List<int>.filled(7, 0);
    for (final session in completed) {
      final completedAt = session.completedAt!.toUtc().toLocal();
      final difference = DateTime(now.year, now.month, now.day)
          .difference(
            DateTime(completedAt.year, completedAt.month, completedAt.day),
          )
          .inDays;
      if (difference >= 0 && difference < 7) {
        dailyMinutes[6 - difference] += session.elapsedSeconds ~/ 60;
      }
    }
    final today = CalendarDate(now.year, now.month, now.day);
    final dates = [
      for (var index = 0; index < 7; index++) today.addDays(index - 6),
    ];
    final labels = [for (final date in dates) _weekday(date)];
    final tooltips = [
      for (final minutes in dailyMinutes)
        '$minutes ${pluralize(minutes, 'focus minute')}',
    ];
    final semanticLabels = [
      for (var index = 0; index < 7; index++)
        '${dates[index].format()}, ${dailyMinutes[index]} ${pluralize(dailyMinutes[index], 'focus minute')}',
    ];
    final total = dailyMinutes.fold<int>(0, (sum, value) => sum + value);
    return Center(
      child: ConstrainedBox(
        key: const ValueKey<String>('stats-focus-block'),
        constraints: const BoxConstraints(
          maxWidth: LockinLayout.readingMaxWidth,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LockinSectionHeading(title: 'Focus trend', eyebrow: detail),
            _BarChart(
              values: dailyMinutes,
              labels: labels,
              tooltips: tooltips,
              semanticLabels: semanticLabels,
              summary: 'Focus minutes over the last 7 days: $total total.',
              emptyMessage: 'No focus minutes recorded in the last 7 days.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ObservationSection extends StatelessWidget {
  const _ObservationSection({
    required this.snapshot,
    required this.commitments,
    required this.today,
  });

  final StatsSnapshot snapshot;
  final List<Commitment> commitments;
  final CalendarDate today;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final overdue = commitments
        .where(
          (item) =>
              item.type == CommitmentType.task &&
              item.status == CommitmentStatus.active &&
              item.dueDate != null &&
              item.dueDate! < today,
        )
        .length;
    final approaching = commitments
        .where(
          (item) =>
              item.type == CommitmentType.task &&
              item.status == CommitmentStatus.active &&
              item.dueDate != null &&
              item.dueDate! >= today &&
              item.dueDate! <= today.addDays(7),
        )
        .length;
    final observations = <(IconData, String, String, Color)>[];
    if (overdue > 0) {
      observations.add((
        Icons.warning_amber_outlined,
        'Review overdue tasks',
        '$overdue active ${pluralize(overdue, 'task')} ${overdue == 1 ? 'is' : 'are'} past ${overdue == 1 ? 'its' : 'their'} due date.',
        colors.danger,
      ));
    }
    if (approaching > 0) {
      observations.add((
        Icons.schedule_outlined,
        'Prepare approaching deadlines',
        '$approaching ${pluralize(approaching, 'task')} ${approaching == 1 ? 'is' : 'are'} due within the next 7 days.',
        colors.warning,
      ));
    }
    if (snapshot.habitConsistency < 70 && snapshot.habitsScheduled > 0) {
      observations.add((
        Icons.loop,
        'Recheck habit consistency',
        'Your recorded habit consistency is ${snapshot.habitConsistency.toStringAsFixed(0)}% in the selected period.',
        colors.warning,
      ));
    }
    if (snapshot.taskRate >= 80 && snapshot.tasksCompleted > 0) {
      observations.add((
        Icons.check_circle_outline,
        'Protect your task rhythm',
        'Task completion is ${snapshot.taskRate.toStringAsFixed(0)}% for the measured tasks.',
        colors.success,
      ));
    }
    if (observations.isEmpty) {
      observations.add((
        Icons.insights_outlined,
        'Build a reliable baseline',
        'Complete tasks, habits, or Focus sessions to unlock more observations.',
        colors.inkSecondary,
      ));
    }
    return Center(
      child: ConstrainedBox(
        key: const ValueKey<String>('stats-observations-block'),
        constraints: const BoxConstraints(
          maxWidth: LockinLayout.readingMaxWidth,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LockinSectionHeading(title: 'Observations'),
            for (var index = 0; index < observations.length; index++) ...[
              if (index > 0) const SizedBox(height: LockinSpacing.space3),
              _ObservationRow(observation: observations[index]),
            ],
          ],
        ),
      ),
    );
  }
}

class _ObservationRow extends StatelessWidget {
  const _ObservationRow({required this.observation});

  final (IconData, String, String, Color) observation;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          observation.$1,
          size: LockinDimensions.iconControl,
          color: observation.$4,
        ),
        const SizedBox(width: LockinSpacing.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                observation.$2,
                style: typography.titleS.copyWith(color: colors.ink),
              ),
              const SizedBox(height: LockinSpacing.space1),
              Text(
                observation.$3,
                style: typography.bodyM.copyWith(color: colors.inkSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({required this.snapshot, required this.habits});

  final StatsSnapshot snapshot;
  final bool habits;

  @override
  Widget build(BuildContext context) {
    final values = [
      for (final day in snapshot.dailyTrend) habits ? day.habits : day.tasks,
    ];
    final labels = [for (final day in snapshot.dailyTrend) _weekday(day.date)];
    final tooltips = [
      for (var index = 0; index < snapshot.dailyTrend.length; index++)
        '${snapshot.dailyTrend[index].date.format()}: ${values[index]} ${habits ? pluralize(values[index], 'habit day') : pluralize(values[index], 'task')}',
    ];
    final semanticLabels = [
      for (var index = 0; index < snapshot.dailyTrend.length; index++)
        '${snapshot.dailyTrend[index].date.format()}, ${values[index]} ${habits ? pluralize(values[index], 'habit day') : pluralize(values[index], 'task')}',
    ];
    final total = values.fold<int>(0, (sum, value) => sum + value);
    final summary = habits
        ? 'Completed habit days over the last ${values.length} ${pluralize(values.length, 'day')}: $total total.'
        : 'Task completions over the last ${values.length} ${pluralize(values.length, 'day')}: $total total.';
    return _BarChart(
      values: values,
      labels: labels,
      tooltips: tooltips,
      semanticLabels: semanticLabels,
      summary: summary,
      emptyMessage: 'No activity in this period.',
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.values,
    required this.labels,
    required this.tooltips,
    required this.semanticLabels,
    required this.summary,
    required this.emptyMessage,
  });

  final List<int> values;
  final List<String> labels;
  final List<String> tooltips;
  final List<String> semanticLabels;
  final String summary;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final maxValue = values.fold<int>(
      0,
      (maximum, value) => value > maximum ? value : maximum,
    );
    if (values.isEmpty || maxValue == 0) {
      return Text(
        emptyMessage,
        style: typography.bodyM.copyWith(color: colors.inkSecondary),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          summary,
          style: typography.bodyS.copyWith(color: colors.inkSecondary),
        ),
        const SizedBox(height: LockinSpacing.space3),
        SizedBox(
          height: LockinDimensions.chartPlotMinHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var index = 0; index < values.length; index++)
                Expanded(
                  child: Semantics(
                    label: semanticLabels[index],
                    child: Tooltip(
                      message: tooltips[index],
                      excludeFromSemantics: true,
                      child: LayoutBuilder(
                        builder: (context, constraints) => Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: _chartBarWidth,
                            height:
                                constraints.maxHeight *
                                (values[index] / maxValue),
                            decoration: BoxDecoration(
                              color: colors.chartPrimary,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(_chartRadius),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(height: LockinSpacing.hairline, color: colors.border),
        const SizedBox(height: LockinSpacing.space2),
        Row(
          children: [
            for (var index = 0; index < labels.length; index++)
              Expanded(
                child: Center(
                  child: Text(
                    labels[index],
                    style: typography.bodyS.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ActivityHeatmap extends StatelessWidget {
  const _ActivityHeatmap({
    required this.activity,
    required this.today,
    required this.haptics,
  });

  final Map<CalendarDate, int> activity;
  final CalendarDate today;
  final bool haptics;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final start = today.addDays(-364);
    final firstMonday = start.addDays(1 - start.weekday);
    final weekCount = (firstMonday.daysBetween(today) ~/ 7) + 1;
    final cellSize = LockinDimensions.heatmapCellMax;
    final gap = LockinDimensions.heatmapGap;
    final activeDays = activity.entries
        .where(
          (entry) =>
              entry.key >= start && entry.key <= today && entry.value > 0,
        )
        .length;
    final summary =
        '$activeDays active ${activeDays == 1 ? 'day' : 'days'} in the last 12 months';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          summary,
          key: const ValueKey<String>('stats-heatmap-summary'),
          style: typography.bodyS.copyWith(color: colors.inkSecondary),
        ),
        const SizedBox(height: LockinSpacing.space3),
        SingleChildScrollView(
          key: const ValueKey<String>('stats-heatmap-scroll'),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(bottom: LockinSpacing.space2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  for (final day in const ['M', '', 'W', '', 'F', '', ''])
                    SizedBox(
                      height: cellSize + gap,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          day,
                          style: typography.bodyS.copyWith(
                            color: colors.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: LockinSpacing.space1),
              for (var week = 0; week < weekCount; week++)
                Column(
                  children: [
                    for (var weekday = 0; weekday < 7; weekday++)
                      _HeatCell(
                        date: firstMonday.addDays(week * 7 + weekday),
                        start: start,
                        today: today,
                        count:
                            activity[firstMonday.addDays(week * 7 + weekday)] ??
                            0,
                        cellSize: cellSize,
                        gap: gap,
                        haptics: haptics,
                      ),
                  ],
                ),
            ],
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: LockinSpacing.space6),
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: LockinSpacing.space1,
            runSpacing: LockinSpacing.space1,
            children: [
              Text(
                'Less',
                style: typography.bodyS.copyWith(color: colors.inkSecondary),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var level = 0; level < 5; level++) ...[
                    if (level > 0)
                      const SizedBox(width: LockinDimensions.heatmapGap),
                    Container(
                      key: ValueKey<String>('stats-heatmap-legend-$level'),
                      width: cellSize,
                      height: cellSize,
                      decoration: BoxDecoration(
                        color: colors.dataViz[level],
                        borderRadius: BorderRadius.circular(_chartRadius),
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                'More',
                style: typography.bodyS.copyWith(color: colors.inkSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeatCell extends StatelessWidget {
  const _HeatCell({
    required this.date,
    required this.start,
    required this.today,
    required this.count,
    required this.cellSize,
    required this.gap,
    required this.haptics,
  });

  final CalendarDate date;
  final CalendarDate start;
  final CalendarDate today;
  final int count;
  final double cellSize;
  final double gap;
  final bool haptics;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final inRange = date >= start && date <= today;
    if (!inRange) {
      return Padding(
        padding: EdgeInsets.only(bottom: gap),
        child: ExcludeSemantics(
          child: SizedBox(width: cellSize, height: cellSize),
        ),
      );
    }
    final cell = Container(
      width: cellSize,
      height: cellSize,
      decoration: BoxDecoration(
        color: colors.dataViz[_heatLevel(count)],
        borderRadius: BorderRadius.circular(_chartRadius),
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: Semantics(
        label: '${date.format()}, $count completed activities',
        button: true,
        child: InkWell(
          key: ValueKey<String>('stats-heat-cell-${date.format()}'),
          borderRadius: BorderRadius.circular(_chartRadius),
          onTap: () {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${date.format()} · $count completed activities'),
              ),
            );
          },
          child: cell,
        ),
      ),
    );
  }
}

class _PlanningRows extends StatelessWidget {
  const _PlanningRows({required this.haptics});

  final bool haptics;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Hairline(color: colors.border),
        _NavigationRow(
          key: const ValueKey<String>('stats-nav-calendar'),
          icon: Icons.calendar_month_outlined,
          title: 'Smart Calendar',
          subtitle: 'Plan tasks and habits across month, week, and day views.',
          onTap: () {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
            context.push(RoutePaths.calendar);
          },
        ),
        _Hairline(color: colors.border),
        _NavigationRow(
          key: const ValueKey<String>('stats-nav-weekly-review'),
          icon: Icons.rate_review_outlined,
          title: 'Weekly review',
          subtitle: 'Review your week and set priorities for the next one.',
          onTap: () {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
            context.push(RoutePaths.weeklyReview);
          },
        ),
        _Hairline(color: colors.border),
      ],
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: LockinSpacing.hairline,
    child: ColoredBox(color: color),
  );
}

class _NavigationRow extends StatelessWidget {
  const _NavigationRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _navigationRowMinHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
          child: Row(
            children: [
              Icon(
                icon,
                size: LockinDimensions.iconControl,
                color: colors.inkSecondary,
              ),
              const SizedBox(width: LockinSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: typography.titleM.copyWith(color: colors.ink),
                    ),
                    const SizedBox(height: LockinSpacing.space1),
                    Text(
                      subtitle,
                      style: typography.bodyS.copyWith(
                        color: colors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: LockinSpacing.space3),
              Icon(
                Icons.chevron_right,
                size: LockinDimensions.iconControl,
                color: colors.inkSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsSkeleton extends StatelessWidget {
  const _StatsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      key: ValueKey<String>('stats-skeleton'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: LockinSkeleton(height: 40, width: 260),
        ),
        SizedBox(height: LockinSpacing.space2),
        Align(
          alignment: Alignment.centerLeft,
          child: LockinSkeleton(height: 14, width: 140),
        ),
        SizedBox(height: LockinSpacing.space6),
        _SkeletonGrid(),
        SizedBox(height: LockinSpacing.space4),
        LockinSkeleton(height: 14, width: 220),
        SizedBox(height: LockinSpacing.space2),
        LockinSkeleton(height: LockinSpacing.indicatorHeight),
        SizedBox(height: LockinSpacing.space8),
        LockinSkeleton(height: 20, width: 150),
        SizedBox(height: LockinSpacing.space3),
        LockinSkeleton(height: 40, width: 110),
        SizedBox(height: LockinSpacing.space2),
        LockinSkeleton(height: 14, width: 230),
        SizedBox(height: LockinSpacing.space4),
        LockinSkeleton(height: LockinDimensions.chartPlotMinHeight),
        SizedBox(height: LockinSpacing.space8),
        LockinSkeleton(height: 20, width: 160),
        SizedBox(height: LockinSpacing.space3),
        LockinSkeleton(height: 40, width: 90),
        SizedBox(height: LockinSpacing.space4),
        LockinSkeleton(height: LockinDimensions.chartPlotMinHeight),
      ],
    );
  }
}

class _SkeletonGrid extends StatelessWidget {
  const _SkeletonGrid();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < 2; row++)
          Padding(
            padding: EdgeInsets.only(
              bottom: row == 0 ? LockinSpacing.space2 : 0,
            ),
            child: const Row(
              children: [
                Expanded(child: LockinSkeleton(height: _metricCellMinHeight)),
                SizedBox(width: LockinSpacing.space2),
                Expanded(child: LockinSkeleton(height: _metricCellMinHeight)),
              ],
            ),
          ),
      ],
    );
  }
}

int _heatLevel(int count) {
  if (count <= 0) return 0;
  if (count == 1) return 1;
  if (count <= 3) return 2;
  if (count <= 5) return 3;
  return 4;
}

String _weekday(CalendarDate date) =>
    const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday - 1];

String _streakLength(int days) =>
    days >= 365 ? '365+ days' : '$days ${pluralize(days, 'day')}';
