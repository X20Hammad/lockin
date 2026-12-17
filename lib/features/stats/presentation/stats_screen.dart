// Statistics overview, seven-day trend, and twelve-month activity heatmap.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../habits/application/habits_providers.dart';
import '../../focus/application/focus_providers.dart';
import '../../gamification/data/gamification_service.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/enums.dart';
import '../../focus/domain/focus_session.dart';
import '../application/stats_providers.dart';
import '../domain/stats_period.dart';
import '../domain/stats_snapshot.dart';

/// Reactive task, habit, streak, and activity statistics.
class StatsScreen extends ConsumerWidget {
  /// Creates the Stats tab.
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(statsPeriodProvider);
    final range = ref.watch(statsDateRangeProvider);
    final today = ref.watch(todayProvider);
    final data = ref.watch(statsSnapshotProvider);
    final commitments = ref.watch(statsCommitmentsProvider);
    final focusHistory = ref.watch(focusHistoryProvider);
    final gamification = ref.watch(gamificationSnapshotProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Performance analytics'), Text('Stats')],
        ),
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: TextButton.icon(
            onPressed: () {
              ref.invalidate(statsCommitmentsProvider);
              ref.invalidate(statsCompletionsProvider);
              ref.invalidate(activeHabitsProvider);
              ref.invalidate(statsSnapshotProvider);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Statistics could not load. Retry'),
          ),
        ),
        data: (snapshot) => ListView(
          key: const PageStorageKey('stats-dashboard'),
          padding: const EdgeInsets.only(bottom: AppConstants.spacing24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacing16,
                AppConstants.spacing16,
                AppConstants.spacing16,
                AppConstants.spacing8,
              ),
              child: SegmentedButton<StatsPeriod>(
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
                onSelectionChanged: (value) =>
                    ref.read(statsPeriodProvider.notifier).select(value.first),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacing16,
              ),
              child: Text(
                '${range.from.format()} – ${range.to.format()}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            _Overview(snapshot: snapshot),
            gamification.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (game) => _GamificationInsight(
                level: game.level.level,
                totalXp: game.level.totalXp,
                unlocked: game.achievements
                    .where((item) => item.isUnlocked)
                    .length,
              ),
            ),
            focusHistory.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (sessions) => _FocusInsight(sessions: sessions),
            ),
            commitments.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (items) => _ObservationCards(
                snapshot: snapshot,
                commitments: items,
                today: today,
              ),
            ),
            _SectionTitle(title: 'Task progress'),
            _MetricCard(
              title: 'Completed',
              value: '${snapshot.tasksCompleted}',
              detail:
                  '${snapshot.tasksIncomplete} active tasks due in this period remain incomplete',
            ),
            _Trend(snapshot: snapshot, habits: false),
            _SectionTitle(title: 'Habit consistency'),
            _MetricCard(
              title: 'Habit consistency',
              value: '${snapshot.habitConsistency.toStringAsFixed(0)}%',
              detail:
                  '${snapshot.habitsCompleted} fully completed habit days. Only scheduled days count toward consistency.',
            ),
            _Trend(snapshot: snapshot, habits: true),
            _SectionTitle(title: 'Activity over the last 12 months'),
            _Heatmap(activity: snapshot.activityByDate, today: today),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacing16,
                AppConstants.spacing16,
                AppConstants.spacing16,
                AppConstants.spacing8,
              ),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: const Text('Smart Calendar'),
                  subtitle: const Text(
                    'Plan tasks and habits across month, week, and day views.',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(RoutePaths.calendar),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacing16,
                AppConstants.spacing24,
                AppConstants.spacing16,
                AppConstants.spacing8,
              ),
              child: Card(
                child: ListTile(
                  title: const Text('Weekly review'),
                  subtitle: const Text(
                    'Review your week and set priorities for the next one.',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(RoutePaths.weeklyReview),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.snapshot});
  final StatsSnapshot snapshot;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppConstants.spacing16),
    child: GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: AppConstants.spacing8,
      mainAxisSpacing: AppConstants.spacing8,
      childAspectRatio: 1.65,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _OverviewValue(
          label: 'Tasks completed',
          value: '${snapshot.tasksCompleted}',
        ),
        _OverviewValue(
          label: 'Habit completions',
          value: '${snapshot.habitsCompleted}',
        ),
        _OverviewValue(
          label: 'Overall completion',
          value: '${snapshot.overallRate.toStringAsFixed(0)}%',
        ),
        _OverviewValue(
          label: 'Current activity streak',
          value: _streakLength(snapshot.currentActivityStreak),
          detail:
              'Best in 12 months: ${_streakLength(snapshot.bestActivityStreak)}',
        ),
        _OverviewValue(
          label: 'Habit streak',
          value: '${snapshot.bestHabitCurrentStreak} days',
          detail: 'Best ${snapshot.bestHabitStreak} days',
        ),
        _OverviewValue(
          label: 'Task completion',
          value: '${snapshot.taskRate.toStringAsFixed(0)}%',
        ),
      ],
    ),
  );
}

class _OverviewValue extends StatelessWidget {
  const _OverviewValue({required this.label, required this.value, this.detail});
  final String label;
  final String value;
  final String? detail;
  @override
  Widget build(BuildContext context) => LockinPanel(
    accent: label == 'Overall completion',
    padding: const EdgeInsets.all(AppConstants.spacing12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: AppConstants.spacing4),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 260),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.12),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            value,
            key: ValueKey(value),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        if (detail != null)
          Text(detail!, style: Theme.of(context).textTheme.labelSmall),
      ],
    ),
  );
}

class _GamificationInsight extends StatelessWidget {
  const _GamificationInsight({
    required this.level,
    required this.totalXp,
    required this.unlocked,
  });

  final int level;
  final int totalXp;
  final int unlocked;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppConstants.spacing16,
      AppConstants.spacing8,
      AppConstants.spacing16,
      AppConstants.spacing8,
    ),
    child: LockinPanel(
      accent: true,
      child: Row(
        children: [
          Icon(Icons.bolt, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: AppConstants.spacing12),
          Expanded(
            child: Text(
              'Level $level · $totalXp XP earned · $unlocked achievements unlocked',
            ),
          ),
        ],
      ),
    ),
  );
}

class _FocusInsight extends StatelessWidget {
  const _FocusInsight({required this.sessions});

  final List<FocusSession> sessions;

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
    final now = DateTime.now();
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
    final maxMinutes = dailyMinutes.fold<int>(
      0,
      (maximum, value) => value > maximum ? value : maximum,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spacing16,
        AppConstants.spacing8,
        AppConstants.spacing16,
        AppConstants.spacing8,
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.center_focus_strong),
                  const SizedBox(width: AppConstants.spacing12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Focus trend',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(detail),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacing12),
              SizedBox(
                height: 72,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var index = 0; index < 7; index++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Tooltip(
                            message: '${dailyMinutes[index]} focus minutes',
                            child: TweenAnimationBuilder<double>(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : AppConstants.durationMedium,
                              tween: Tween(
                                begin: 0,
                                end: maxMinutes == 0
                                    ? 0
                                    : 54 * dailyMinutes[index] / maxMinutes,
                              ),
                              builder: (context, height, _) => Container(
                                height: height,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Theme.of(context).colorScheme.primary,
                                      Theme.of(context).colorScheme.secondary,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ObservationCards extends StatelessWidget {
  const _ObservationCards({
    required this.snapshot,
    required this.commitments,
    required this.today,
  });

  final StatsSnapshot snapshot;
  final List<Commitment> commitments;
  final CalendarDate today;

  @override
  Widget build(BuildContext context) {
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

    final observations = <(IconData, String, String)>[];
    if (overdue > 0) {
      observations.add((
        Icons.warning_amber_outlined,
        'Review overdue tasks',
        '$overdue active task${overdue == 1 ? '' : 's'} are past their due date.',
      ));
    }
    if (approaching > 0) {
      observations.add((
        Icons.schedule_outlined,
        'Prepare approaching deadlines',
        '$approaching task${approaching == 1 ? '' : 's'} are due within the next 7 days.',
      ));
    }
    if (snapshot.habitConsistency < 70 && snapshot.habitsScheduled > 0) {
      observations.add((
        Icons.loop,
        'Recheck habit consistency',
        'Your recorded habit consistency is ${snapshot.habitConsistency.toStringAsFixed(0)}% in the selected period.',
      ));
    }
    if (snapshot.taskRate >= 80 && snapshot.tasksCompleted > 0) {
      observations.add((
        Icons.check_circle_outline,
        'Protect your task rhythm',
        'Task completion is ${snapshot.taskRate.toStringAsFixed(0)}% for the measured tasks.',
      ));
    }
    if (observations.isEmpty) {
      observations.add((
        Icons.insights_outlined,
        'Build a reliable baseline',
        'Complete tasks, habits, or Focus sessions to unlock more observations.',
      ));
    }
    return Column(
      children: [
        const LockinSectionHeading(
          title: 'Observations',
          eyebrow: 'Deterministic insights',
        ),
        for (final observation in observations)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacing16,
              vertical: AppConstants.spacing4,
            ),
            child: Card(
              child: ListTile(
                leading: Icon(
                  observation.$1,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                title: Text(observation.$2),
                subtitle: Text(observation.$3),
              ),
            ),
          ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.detail,
  });
  final String title;
  final String value;
  final String detail;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(
      horizontal: AppConstants.spacing16,
      vertical: AppConstants.spacing4,
    ),
    child: ListTile(
      title: Text(title),
      trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(detail),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppConstants.spacing16,
      AppConstants.spacing16,
      AppConstants.spacing16,
      AppConstants.spacing4,
    ),
    child: Text(title, style: Theme.of(context).textTheme.titleLarge),
  );
}

class _Trend extends StatelessWidget {
  const _Trend({required this.snapshot, required this.habits});
  final StatsSnapshot snapshot;
  final bool habits;
  @override
  Widget build(BuildContext context) {
    final values = snapshot.dailyTrend
        .map((day) => habits ? day.habits : day.tasks)
        .toList();
    final maxValue = values.fold<int>(
      0,
      (maximum, value) => value > maximum ? value : maximum,
    );
    final content = values.every((value) => value == 0)
        ? const Text('No activity in this part of the selected period yet.')
        : Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var index = 0; index < snapshot.dailyTrend.length; index++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Tooltip(
                          message:
                              '${snapshot.dailyTrend[index].date.format()}: ${values[index]} ${habits ? 'habit days' : 'tasks'}',
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: 0,
                              end: 72 * values[index] / maxValue,
                            ),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 520),
                            curve: Curves.easeOutCubic,
                            builder: (context, height, _) => Container(
                              height: height,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Theme.of(context).colorScheme.primary,
                                    Theme.of(context).colorScheme.secondary,
                                  ],
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacing4),
                        Text(
                          _weekday(snapshot.dailyTrend[index].date),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacing16,
        vertical: AppConstants.spacing4,
      ),
      child: LockinPanel(
        padding: const EdgeInsets.all(AppConstants.spacing12),
        child: SizedBox(height: 100, child: content),
      ),
    );
  }

  String _weekday(CalendarDate date) =>
      const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday - 1];
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.activity, required this.today});
  final Map<CalendarDate, int> activity;
  final CalendarDate today;
  static const double _cell = 11;
  static const double _gap = 3;
  @override
  Widget build(BuildContext context) {
    final start = today.addDays(-364);
    final firstMonday = start.addDays(1 - start.weekday);
    final weekCount = (firstMonday.daysBetween(today) ~/ 7) + 1;
    final neutral = Theme.of(context).colorScheme.surfaceContainerHighest;
    final primary = Theme.of(context).colorScheme.primary;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.spacing16),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      for (final day in const ['M', '', 'W', '', 'F', '', ''])
                        SizedBox(
                          height: _cell + _gap,
                          width: AppConstants.spacing16,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              day,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        ),
                    ],
                  ),
                  for (var week = 0; week < weekCount; week++)
                    Padding(
                      padding: const EdgeInsets.only(right: _gap),
                      child: Column(
                        children: [
                          for (var weekday = 0; weekday < 7; weekday++)
                            _HeatCell(
                              date: firstMonday.addDays(week * 7 + weekday),
                              start: start,
                              today: today,
                              count:
                                  activity[firstMonday.addDays(
                                    week * 7 + weekday,
                                  )] ??
                                  0,
                              neutral: neutral,
                              primary: primary,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacing8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('Less', style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(width: AppConstants.spacing4),
                for (var level = 0; level < 5; level++)
                  Container(
                    width: _cell,
                    height: _cell,
                    margin: const EdgeInsets.only(right: _gap),
                    decoration: BoxDecoration(
                      color: _heatColor(context, level, neutral, primary),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                Text('More', style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeatCell extends StatelessWidget {
  const _HeatCell({
    required this.date,
    required this.start,
    required this.today,
    required this.count,
    required this.neutral,
    required this.primary,
  });
  final CalendarDate date;
  final CalendarDate start;
  final CalendarDate today;
  final int count;
  final Color neutral;
  final Color primary;
  @override
  Widget build(BuildContext context) {
    final inRange = date >= start && date <= today;
    final level = !inRange || count == 0
        ? 0
        : count == 1
        ? 1
        : count <= 3
        ? 2
        : count <= 5
        ? 3
        : 4;
    return InkWell(
      onTap: inRange
          ? () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${date.format()} · $count completed activities'),
              ),
            )
          : null,
      borderRadius: BorderRadius.circular(2),
      child: Semantics(
        label: '${date.format()}, $count completed activities',
        button: inRange,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 260),
          width: _Heatmap._cell,
          height: _Heatmap._cell,
          margin: const EdgeInsets.only(bottom: _Heatmap._gap),
          decoration: BoxDecoration(
            color: _heatColor(context, level, neutral, primary),
            borderRadius: BorderRadius.circular(3),
            border: count > 0
                ? Border.all(
                    color: Theme.of(context).colorScheme.secondary
                        .withValues(alpha: 0.25),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

Color _heatColor(
  BuildContext context,
  int level,
  Color neutral,
  Color primary,
) {
  if (level == 0) return neutral;
  final accent = Color.lerp(
    primary,
    Theme.of(context).colorScheme.secondary,
    (level - 1) / 3,
  )!;
  return Color.lerp(neutral, accent, 0.36 + 0.2 * (level - 1))!;
}

String _streakLength(int days) => days >= 365 ? '365+ days' : '$days days';
