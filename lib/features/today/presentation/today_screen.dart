// Quiet Ledger daily workspace for priorities, habits, tasks, and progress.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../../gamification/data/gamification_service.dart';
import '../../gamification/domain/gamification_snapshot.dart';
import '../../habits/application/habit_streak_controller.dart';
import '../../habits/application/habits_providers.dart';
import '../../habits/domain/habit_item.dart';
import '../../habits/presentation/widgets/habit_completion_button.dart';
import '../../habits/presentation/widgets/habit_streak_badge.dart';
import '../../tasks/application/tasks_providers.dart';
import '../../tasks/domain/task_item.dart';
import '../application/today_providers.dart';
import '../domain/daily_top_three_item.dart';
import 'widgets/top_three_picker_sheet.dart';

/// Fixed width of the Top 3 slot-number column from FOUNDATIONS.md section 4.6.
const double _topThreeNumberWidth = 32;

/// Main date-aware Quiet Ledger daily workspace.
class TodayScreen extends ConsumerWidget {
  /// Creates the workspace.
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final progress = ref.watch(todayProgressProvider);
    final tasks = ref.watch(todayTaskItemsProvider);
    final habits = ref.watch(habitsDueTodayProvider);
    final topThree = ref.watch(dailyTopThreeProvider);
    final allTasks = ref.watch(allActiveTaskItemsProvider);
    final gamification = ref.watch(gamificationSnapshotProvider);
    final hour = ref.watch(clockProvider).now().toLocal().hour;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';

    return RefreshIndicator(
      onRefresh: () async {
        lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
        ref.read(todayProvider.notifier).refresh();
        await Future<void>.delayed(const Duration(milliseconds: 100));
      },
      child: LockinPage(
        contentWidth: LockinPageContentWidth.reading,
        bottomClearance: LockinPageBottomClearance.navigation,
        appBarActions: [
          IconButton(
            tooltip: 'Start focus session',
            onPressed: () {
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
              context.push('/focus');
            },
            icon: const Icon(Icons.center_focus_strong),
          ),
          IconButton(
            tooltip: 'Open all tasks',
            onPressed: () {
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
              context.go('/tasks');
            },
            icon: const Icon(Icons.checklist),
          ),
        ],
        header: LockinPageHeader(
          overline: _formatDateOverline(today),
          title: greeting,
          supportingText: 'One clear next step.',
          hero: true,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StatusBlock(
              gamification: gamification,
              progress: progress,
              onRetryProgress: () {
                lockinHaptic(
                  enabled: haptics,
                  kind: LockinHapticKind.selection,
                );
                ref.invalidate(todayProgressProvider);
                ref.invalidate(todayTaskItemsProvider);
                ref.invalidate(habitsDueTodayProvider);
              },
            ),
            _TodaySectionHeading(
              title: 'Top 3',
              action: 'Choose tasks',
              onAction: () {
                lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
                topThree.whenData(
                  (items) => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => TopThreePickerSheet(
                      date: today,
                      selectedIds: items
                          .map((item) => item.commitmentId)
                          .toSet(),
                    ),
                  ),
                );
              },
            ),
            topThree.when(
              loading: () =>
                  const _SectionSkeleton(rowCount: 3, minRowHeight: 56),
              error: (error, _) => _InlineError(
                message: "Couldn't load the Top 3.",
                onRetry: () {
                  lockinHaptic(
                    enabled: haptics,
                    kind: LockinHapticKind.selection,
                  );
                  ref.invalidate(dailyTopThreeProvider);
                },
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const _InlineEmpty(
                    text: 'Pick up to three tasks to focus on today.',
                  );
                }
                return allTasks.when(
                  loading: () =>
                      const _SectionSkeleton(rowCount: 3, minRowHeight: 56),
                  error: (error, _) => _InlineError(
                    message: "Couldn't load tasks.",
                    onRetry: () {
                      lockinHaptic(
                        enabled: haptics,
                        kind: LockinHapticKind.selection,
                      );
                      ref.invalidate(allActiveTaskItemsProvider);
                    },
                  ),
                  data: (taskItems) {
                    final rows = <Widget>[];
                    for (final item in items) {
                      TaskItem? task;
                      for (final candidate in taskItems) {
                        if (candidate.commitment.id == item.commitmentId) {
                          task = candidate;
                          break;
                        }
                      }
                      if (task == null) continue;
                      final resolved = task;
                      rows.add(
                        _TopThreeRow(
                          selection: item,
                          task: resolved,
                          onUp: () => _moveTopThree(
                            context,
                            ref,
                            today,
                            items,
                            item,
                            -1,
                            haptics,
                          ),
                          onDown: () => _moveTopThree(
                            context,
                            ref,
                            today,
                            items,
                            item,
                            1,
                            haptics,
                          ),
                          onRemove: () => _removeTopThree(
                            context,
                            ref,
                            today,
                            item.commitmentId,
                            haptics,
                          ),
                          onToggle: (done) {
                            lockinHaptic(enabled: haptics, success: done);
                            _setTaskCompleted(
                              context,
                              ref,
                              item.commitmentId,
                              done,
                            );
                          },
                        ),
                      );
                    }
                    if (rows.isEmpty) {
                      return const _InlineEmpty(
                        text: 'Pick up to three tasks to focus on today.',
                      );
                    }
                    return Column(children: rows);
                  },
                );
              },
            ),
            _TodaySectionHeading(
              title: 'Habits',
              action: 'All habits',
              onAction: () {
                lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
                context.go('/habits');
              },
            ),
            habits.when(
              loading: () =>
                  const _SectionSkeleton(rowCount: 2, minRowHeight: 72),
              error: (error, _) => _InlineError(
                message: "Couldn't load habits.",
                onRetry: () {
                  lockinHaptic(
                    enabled: haptics,
                    kind: LockinHapticKind.selection,
                  );
                  ref.invalidate(habitsDueTodayProvider);
                },
              ),
              data: (items) => items.isEmpty
                  ? _InlineEmpty(
                      text: 'No habits scheduled today.',
                      action: 'Create a habit',
                      onAction: () {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.light,
                        );
                        context.push('/habits/new');
                      },
                    )
                  : Column(
                      children: [
                        for (final item in items)
                          _HabitRow(
                            item: item,
                            today: today,
                            onOpen: () {
                              lockinHaptic(
                                enabled: haptics,
                                kind: LockinHapticKind.light,
                              );
                              context.push('/habits/${item.commitment.id}');
                            },
                            onChanged: (count) async {
                              lockinHaptic(
                                enabled: haptics,
                                success: count >= item.commitment.targetCount,
                              );
                              try {
                                await ref
                                    .read(habitStreakControllerProvider)
                                    .setCount(item.commitment.id, today, count);
                              } on Exception {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Could not update this habit.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                      ],
                    ),
            ),
            _TodaySectionHeading(
              title: 'Tasks',
              action: 'All tasks',
              onAction: () {
                lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
                context.go('/tasks');
              },
            ),
            tasks.when(
              loading: () =>
                  const _SectionSkeleton(rowCount: 2, minRowHeight: 64),
              error: (error, _) => _InlineError(
                message: "Couldn't load tasks.",
                onRetry: () {
                  lockinHaptic(
                    enabled: haptics,
                    kind: LockinHapticKind.selection,
                  );
                  ref.invalidate(todayTaskItemsProvider);
                },
              ),
              data: (items) {
                final overdue = items
                    .where((item) => item.isOverdue(today))
                    .toList(growable: false);
                final due = items
                    .where((item) => item.commitment.dueDate == today)
                    .toList(growable: false);
                if (overdue.isEmpty && due.isEmpty) {
                  return _InlineEmpty(
                    text: 'Nothing is due today. You can add a task whenever you are ready.',
                    action: 'Create a task',
                    onAction: () {
                      lockinHaptic(
                        enabled: haptics,
                        kind: LockinHapticKind.light,
                      );
                      context.push('/tasks/new');
                    },
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (overdue.isNotEmpty) ...[
                      const _GroupLabel('Overdue'),
                      for (final item in overdue)
                        _TaskRow(
                          item: item,
                          overdue: true,
                          onToggle: () {
                            final completed = !item.isCompleted;
                            lockinHaptic(enabled: haptics, success: completed);
                            _setTaskCompleted(
                              context,
                              ref,
                              item.commitment.id,
                              completed,
                            );
                          },
                        ),
                    ],
                    if (due.isNotEmpty) ...[
                      const _GroupLabel('Due today'),
                      for (final item in due)
                        _TaskRow(
                          item: item,
                          onToggle: () {
                            final completed = !item.isCompleted;
                            lockinHaptic(enabled: haptics, success: completed);
                            _setTaskCompleted(
                              context,
                              ref,
                              item.commitment.id,
                              completed,
                            );
                          },
                        ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDateOverline(CalendarDate date) =>
    DateFormat('EEE, MMM d')
        .format(DateTime.utc(date.year, date.month, date.day));

Future<void> _setTaskCompleted(
  BuildContext context,
  WidgetRef ref,
  String taskId,
  bool completed,
) async {
  try {
    await ref.read(taskRepositoryProvider).setCompleted(taskId, completed);
  } on Exception {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update this task.')),
      );
    }
  }
}

Future<void> _removeTopThree(
  BuildContext context,
  WidgetRef ref,
  CalendarDate date,
  String commitmentId,
  bool haptics,
) async {
  lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
  try {
    await ref
        .read(dailyTopThreeRepositoryProvider)
        .removeTask(date, commitmentId);
  } on Exception {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not remove this Top 3 task.')),
      );
    }
  }
}

Future<void> _moveTopThree(
  BuildContext context,
  WidgetRef ref,
  CalendarDate date,
  List<DailyTopThreeItem> items,
  DailyTopThreeItem item,
  int delta,
  bool haptics,
) async {
  final index = items.indexOf(item);
  final target = index + delta;
  if (target < 0 || target >= items.length) return;
  lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
  final ids = items.map((entry) => entry.commitmentId).toList();
  final moved = ids.removeAt(index);
  ids.insert(target, moved);
  try {
    await ref.read(dailyTopThreeRepositoryProvider).reorder(date, ids);
  } on Exception {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not reorder the Top 3.')),
      );
    }
  }
}

class _TodaySectionHeading extends StatelessWidget {
  const _TodaySectionHeading({
    required this.title,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stackAction =
            constraints.maxWidth < 320 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.4;
        if (!stackAction) {
          return LockinSectionHeading(
            title: title,
            action: action,
            onAction: onAction,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LockinSectionHeading(title: title),
            Padding(
              padding: const EdgeInsets.only(bottom: LockinSpacing.space1),
              child: TextButton(onPressed: onAction, child: Text(action)),
            ),
          ],
        );
      },
    );
  }
}

class _StatusBlock extends StatelessWidget {
  const _StatusBlock({
    required this.gamification,
    required this.progress,
    required this.onRetryProgress,
  });

  final AsyncValue<GamificationSnapshot> gamification;
  final AsyncValue<TodayProgress> progress;
  final VoidCallback onRetryProgress;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      gamification.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const SizedBox.shrink(),
        data: (snapshot) => _GamificationStatus(snapshot: snapshot),
      ),
      progress.when(
        loading: () => const _ProgressSkeleton(),
        error: (_, _) => _InlineError(
          message: "Couldn't load this section.",
          onRetry: onRetryProgress,
        ),
        data: (value) => _ProgressSummary(progress: value),
      ),
    ],
  );
}

class _GamificationStatus extends StatelessWidget {
  const _GamificationStatus({required this.snapshot});

  final GamificationSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final label =
        'Level ${snapshot.level.level}  ·  ${snapshot.level.totalXp} XP';
    return Padding(
      padding: const EdgeInsets.only(bottom: LockinSpacing.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: typography.labelM.copyWith(color: colors.inkSecondary),
          ),
          const SizedBox(height: LockinSpacing.space2),
          _ProgressRule(value: snapshot.level.progress, semanticLabel: label),
        ],
      ),
    );
  }
}

class _ProgressSummary extends StatelessWidget {
  const _ProgressSummary({required this.progress});

  final TodayProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final total = progress.tasksTotal + progress.habitsTotal;
    final done = progress.tasksDone + progress.habitsDone;
    final summary = total == 0
        ? 'No commitments scheduled'
        : '$done of $total commitments complete';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(summary, style: typography.labelL.copyWith(color: colors.ink)),
        const SizedBox(height: LockinSpacing.space1),
        Text(
          'Tasks ${progress.tasksDone}/${progress.tasksTotal}  ·  Habits ${progress.habitsDone}/${progress.habitsTotal}',
          style: typography.bodyS.copyWith(color: colors.inkSecondary),
        ),
        const SizedBox(height: LockinSpacing.space2),
        _ProgressRule(value: progress.ratio, semanticLabel: summary),
      ],
    );
  }
}

class _ProgressRule extends StatelessWidget {
  const _ProgressRule({required this.value, required this.semanticLabel});

  final double value;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final clamped = value.isNaN ? 0.0 : value.clamp(0.0, 1.0).toDouble();
    return Semantics(
      label: semanticLabel,
      value: '${(clamped * 100).round()}%',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: clamped,
            minHeight: LockinSpacing.indicatorHeight,
            color: colors.progressFill,
            backgroundColor: colors.progressTrack,
          ),
        ),
      ),
    );
  }
}

class _ProgressSkeleton extends StatelessWidget {
  const _ProgressSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LockinSkeleton(height: 16, width: 220),
      SizedBox(height: LockinSpacing.space2),
      LockinSkeleton(height: 12, width: 160),
      SizedBox(height: LockinSpacing.space2),
      SizedBox(
        width: double.infinity,
        child: LockinSkeleton(height: LockinSpacing.indicatorHeight),
      ),
    ],
  );
}

class _TopThreeRow extends StatelessWidget {
  const _TopThreeRow({
    required this.selection,
    required this.task,
    required this.onUp,
    required this.onDown,
    required this.onRemove,
    required this.onToggle,
  });

  final DailyTopThreeItem selection;
  final TaskItem task;
  final VoidCallback onUp;
  final VoidCallback onDown;
  final VoidCallback onRemove;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final number = Text(
      '${selection.position}'.padLeft(2, '0'),
      style: typography.labelL.copyWith(
        color: colors.inkSecondary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final checkbox = SizedBox.square(
      dimension: LockinDimensions.touchTarget,
      child: Checkbox(
        value: task.isCompleted,
        onChanged: (value) => onToggle(value ?? false),
        semanticLabel: task.isCompleted
            ? 'Mark ${task.commitment.title} open'
            : 'Complete ${task.commitment.title}',
      ),
    );
    final title = Text(
      task.commitment.title,
      style: typography.bodyL.copyWith(
        color: task.isCompleted ? colors.inkSecondary : colors.ink,
        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
        decorationColor: colors.inkSecondary,
      ),
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Move up',
          onPressed: onUp,
          iconSize: LockinDimensions.iconControl,
          icon: const Icon(Icons.arrow_upward),
        ),
        IconButton(
          tooltip: 'Move down',
          onPressed: onDown,
          iconSize: LockinDimensions.iconControl,
          icon: const Icon(Icons.arrow_downward),
        ),
        IconButton(
          tooltip: 'Remove from Top 3',
          onPressed: onRemove,
          iconSize: LockinDimensions.iconControl,
          icon: const Icon(Icons.close),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stackActions =
                  constraints.maxWidth < 440 ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.4;
              if (stackActions) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: _topThreeNumberWidth,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: LockinSpacing.space3,
                        ),
                        child: number,
                      ),
                    ),
                    const SizedBox(width: LockinSpacing.space2),
                    checkbox,
                    const SizedBox(width: LockinSpacing.space1),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: LockinSpacing.space3,
                            ),
                            child: title,
                          ),
                          actions,
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(width: _topThreeNumberWidth, child: number),
                  const SizedBox(width: LockinSpacing.space2),
                  checkbox,
                  const SizedBox(width: LockinSpacing.space1),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: LockinSpacing.space3,
                      ),
                      child: title,
                    ),
                  ),
                  actions,
                ],
              );
            },
          ),
        ),
        Divider(
          height: LockinSpacing.hairline,
          thickness: LockinSpacing.hairline,
          color: colors.border,
          indent:
              _topThreeNumberWidth +
              LockinSpacing.space2 +
              LockinDimensions.touchTarget +
              LockinSpacing.space1,
        ),
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.item,
    required this.today,
    required this.onOpen,
    required this.onChanged,
  });

  final HabitItem item;
  final CalendarDate today;
  final VoidCallback onOpen;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final count = item.countOn(today);
    final target = item.commitment.targetCount;
    final stepper = HabitCompletionButton(
      count: count,
      target: target,
      onChanged: onChanged,
    );
    final info = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: LockinDimensions.touchTarget,
      ),
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.commitment.title,
                style: typography.bodyL.copyWith(color: colors.ink),
              ),
              const SizedBox(height: LockinSpacing.space1),
              Text(
                '$count of $target',
                style: typography.bodyS.copyWith(color: colors.inkSecondary),
              ),
              _TodayStreak(id: item.commitment.id, today: today),
            ],
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LockinDimensions.habitRowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stackTrailing =
                    constraints.maxWidth < 300 ||
                    MediaQuery.textScalerOf(context).scale(1) > 1.4;
                if (stackTrailing) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      info,
                      Align(alignment: Alignment.centerRight, child: stepper),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: info),
                    const SizedBox(width: LockinSpacing.space2),
                    stepper,
                  ],
                );
              },
            ),
          ),
        ),
        Divider(
          height: LockinSpacing.hairline,
          thickness: LockinSpacing.hairline,
          color: colors.border,
        ),
      ],
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.item,
    required this.onToggle,
    this.overdue = false,
  });

  final TaskItem item;
  final VoidCallback onToggle;
  final bool overdue;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final completed = item.isCompleted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LockinDimensions.taskRowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space2),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: LockinDimensions.touchTarget,
                  child: Checkbox(
                    value: completed,
                    onChanged: (_) => onToggle(),
                    semanticLabel: completed
                        ? 'Mark ${item.commitment.title} open'
                        : 'Complete ${item.commitment.title}',
                  ),
                ),
                const SizedBox(width: LockinSpacing.space1),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.commitment.title,
                        style: typography.bodyL.copyWith(
                          color: completed ? colors.inkSecondary : colors.ink,
                          decoration: completed
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: colors.inkSecondary,
                        ),
                      ),
                      if (overdue) ...[
                        const SizedBox(height: LockinSpacing.space1),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: LockinDimensions.iconInline,
                              color: colors.danger,
                              semanticLabel: 'Overdue',
                            ),
                            const SizedBox(width: LockinSpacing.space1),
                            Text(
                              'Overdue',
                              style: typography.bodyS.copyWith(
                                color: colors.danger,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Divider(
          height: LockinSpacing.hairline,
          thickness: LockinSpacing.hairline,
          color: colors.border,
          indent: LockinDimensions.touchTarget + LockinSpacing.space1,
        ),
      ],
    );
  }
}

class _TodayStreak extends ConsumerWidget {
  const _TodayStreak({required this.id, required this.today});

  final String id;
  final CalendarDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(habitStreakProvider((id: id, today: today)));
    return HabitStreakBadge(count: streak.current);
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: LockinSpacing.space6,
      bottom: LockinSpacing.space2,
    ),
    child: Semantics(header: true, child: LockinEyebrow(title)),
  );
}

class _SectionSkeleton extends StatelessWidget {
  const _SectionSkeleton({required this.rowCount, required this.minRowHeight});

  final int rowCount;
  final double minRowHeight;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var index = 0; index < rowCount; index++) ...[
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: minRowHeight),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: LockinSpacing.space2),
            child: Row(
              children: [
                LockinSkeleton(height: 20, width: 20),
                SizedBox(width: LockinSpacing.space3),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LockinSkeleton(height: 16, width: 180),
                      SizedBox(height: LockinSpacing.space2),
                      LockinSkeleton(height: 12, width: 120),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (index < rowCount - 1)
          const Divider(
            height: LockinSpacing.hairline,
            thickness: LockinSpacing.hairline,
          ),
      ],
    ],
  );
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: typography.bodyM.copyWith(color: colors.inkSecondary),
          ),
          if (action != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: LockinSpacing.space1),
            child: Icon(
              Icons.error_outline,
              size: LockinDimensions.iconControl,
              color: colors.danger,
            ),
          ),
          const SizedBox(width: LockinSpacing.space2),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: typography.bodyM.copyWith(color: colors.ink),
                ),
                const SizedBox(height: LockinSpacing.space1),
                Text(
                  'Try again. Your data is stored on this device.',
                  style: typography.bodyS.copyWith(color: colors.inkSecondary),
                ),
                TextButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
