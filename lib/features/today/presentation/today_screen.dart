// Daily dashboard for task and habit progress, priorities, and due work.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../habits/application/habit_streak_controller.dart';
import '../../habits/application/habits_providers.dart';
import '../../habits/presentation/widgets/habit_completion_button.dart';
import '../../tasks/application/tasks_providers.dart';
import '../../tasks/domain/task_item.dart';
import '../../gamification/data/gamification_service.dart';
import '../application/today_providers.dart';
import '../domain/daily_top_three_item.dart';
import 'widgets/top_three_picker_sheet.dart';
import '../../../core/widgets/lockin_motion.dart';

/// Main date-aware Lockin dashboard.
class TodayScreen extends ConsumerWidget {
  /// Creates the dashboard.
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
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            tooltip: 'Start focus session',
            onPressed: () => context.push('/focus'),
            icon: const Icon(Icons.center_focus_strong),
          ),
          IconButton(
            tooltip: 'Open all tasks',
            onPressed: () => context.go('/tasks'),
            icon: const Icon(Icons.checklist),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(todayProvider.notifier).refresh();
          await Future<void>.delayed(const Duration(milliseconds: 100));
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: LockinPanel(
                accent: true,
                padding: const EdgeInsets.all(AppConstants.spacing20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LockinEyebrow('Command center  /  Today'),
                    const SizedBox(height: AppConstants.spacing8),
                    Text(
                      greeting,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppConstants.spacing4),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: AppConstants.iconSmall,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        const SizedBox(width: AppConstants.spacing8),
                        Text(
                          today.format(),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacing8),
                    Text(
                      'A steady day starts with one clear next step.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            gamification.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (snapshot) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: LockinPanel(
                  child: Row(
                    children: [
                      Icon(
                        Icons.bolt,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      const SizedBox(width: AppConstants.spacing12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Level ${snapshot.level.level}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppConstants.spacing4),
                            TweenAnimationBuilder<double>(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : AppConstants.durationMedium,
                              tween: Tween(
                                begin: 0,
                                end: snapshot.level.progress,
                              ),
                              builder: (context, value, _) =>
                                  LinearProgressIndicator(value: value),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacing12),
                      Text('${snapshot.level.totalXp} XP'),
                    ],
                  ),
                ),
              ),
            ),
            progress.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppConstants.spacing16,
                  vertical: AppConstants.spacing8,
                ),
                child: LockinPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LockinSkeleton(height: 18, width: 160),
                      SizedBox(height: AppConstants.spacing12),
                      LockinSkeleton(height: 8),
                    ],
                  ),
                ),
              ),
              error: (error, _) => _Retry(
                onRetry: () {
                  ref.invalidate(todayProgressProvider);
                  ref.invalidate(todayTaskItemsProvider);
                  ref.invalidate(habitsDueTodayProvider);
                },
              ),
              data: (value) => _ProgressCard(progress: value),
            ),
            _SectionHeader(
              title: 'Daily Top 3',
              action: 'Choose tasks',
              onAction: () => topThree.whenData(
                (items) => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => TopThreePickerSheet(
                    date: today,
                    selectedIds: items.map((item) => item.commitmentId).toSet(),
                  ),
                ),
              ),
            ),
            topThree.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) =>
                  _Retry(onRetry: () => ref.invalidate(dailyTopThreeProvider)),
              data: (items) => items.isEmpty
                  ? const _InlineEmpty(
                      text: 'Pick up to three tasks to focus on today.',
                    )
                  : allTasks.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) => _Retry(
                        onRetry: () =>
                            ref.invalidate(allActiveTaskItemsProvider),
                      ),
                      data: (taskItems) => Column(
                        children: [
                          for (final item in items)
                            if (taskItems.any(
                              (task) => task.commitment.id == item.commitmentId,
                            ))
                              _TopThreeRow(
                                selection: item,
                                task: taskItems.firstWhere(
                                  (task) =>
                                      task.commitment.id == item.commitmentId,
                                ),
                                onUp: () => _moveTopThree(
                                  context,
                                  ref,
                                  today,
                                  items,
                                  item,
                                  -1,
                                ),
                                onDown: () => _moveTopThree(
                                  context,
                                  ref,
                                  today,
                                  items,
                                  item,
                                  1,
                                ),
                                onRemove: () async {
                                  try {
                                    await ref
                                        .read(dailyTopThreeRepositoryProvider)
                                        .removeTask(today, item.commitmentId);
                                  } on Exception {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Could not remove this Top 3 task.',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                                onToggle: (done) async {
                                  try {
                                    await ref
                                        .read(taskRepositoryProvider)
                                        .setCompleted(item.commitmentId, done);
                                  } on Exception {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Could not update this task.',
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
            ),
            _SectionHeader(
              title: 'Habits',
              action: 'All habits',
              onAction: () => context.go('/habits'),
            ),
            habits.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  _Retry(onRetry: () => ref.invalidate(habitsDueTodayProvider)),
              data: (items) => items.isEmpty
                  ? _EmptySection(
                      text: 'No habits scheduled today.',
                      action: 'Create a habit',
                      onAction: () => context.push('/habits/new'),
                    )
                  : Column(
                      children: [
                        for (final item in items)
                          Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppConstants.spacing16,
                              vertical: AppConstants.spacing4,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => context.push(
                                        '/habits/${item.commitment.id}',
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.commitment.title,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          Text(
                                            '${item.countOn(today)} of ${item.commitment.targetCount}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                          _TodayStreak(
                                            id: item.commitment.id,
                                            today: today,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  HabitCompletionButton(
                                    count: item.countOn(today),
                                    target: item.commitment.targetCount,
                                    onChanged: (count) async {
                                      try {
                                        await ref
                                            .read(habitStreakControllerProvider)
                                            .setCount(
                                              item.commitment.id,
                                              today,
                                              count,
                                            );
                                      } on Exception {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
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
                          ),
                      ],
                    ),
            ),
            _SectionHeader(
              title: 'Tasks',
              action: 'All tasks',
              onAction: () => context.go('/tasks'),
            ),
            tasks.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  _Retry(onRetry: () => ref.invalidate(todayTaskItemsProvider)),
              data: (items) {
                final overdue = items
                    .where((item) => item.isOverdue(today))
                    .toList();
                final due = items
                    .where((item) => item.commitment.dueDate == today)
                    .toList();
                if (overdue.isEmpty && due.isEmpty) {
                  return _EmptySection(
                    text: 'Nothing is due today. You can add a task whenever you are ready.',
                    action: 'Create a task',
                    onAction: () => context.push('/tasks/new'),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (overdue.isNotEmpty) ...[
                      _Subheading(
                        title: 'Overdue',
                        color: Theme.of(context).colorScheme.error,
                      ),
                      for (final item in overdue)
                        _TaskRow(
                          item: item,
                          overdue: true,
                          onToggle: () async {
                            try {
                              await ref
                                  .read(taskRepositoryProvider)
                                  .setCompleted(
                                    item.commitment.id,
                                    !item.isCompleted,
                                  );
                            } on Exception {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Could not update this task.',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                    ],
                    if (due.isNotEmpty) ...[
                      const _Subheading(title: 'Due today'),
                      for (final item in due)
                        _TaskRow(
                          item: item,
                          onToggle: () async {
                            try {
                              await ref
                                  .read(taskRepositoryProvider)
                                  .setCompleted(
                                    item.commitment.id,
                                    !item.isCompleted,
                                  );
                            } on Exception {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Could not update this task.',
                                    ),
                                  ),
                                );
                              }
                            }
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

Future<void> _moveTopThree(
  BuildContext context,
  WidgetRef ref,
  CalendarDate date,
  List<DailyTopThreeItem> items,
  DailyTopThreeItem item,
  int delta,
) async {
  final index = items.indexOf(item);
  final target = index + delta;
  if (target < 0 || target >= items.length) return;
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress});
  final TodayProgress progress;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacing16),
    child: LockinPanel(
      accent: true,
      child: Row(
        children: [
          SizedBox.square(
            dimension: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress.ratio),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 650),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 5,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHigh,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                Text(
                  '${(progress.ratio * 100).round()}%',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spacing16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LockinEyebrow('Daily progress'),
                const SizedBox(height: AppConstants.spacing4),
                Text(
                  progress.tasksTotal + progress.habitsTotal == 0
                      ? 'No commitments scheduled'
                      : '${progress.tasksDone + progress.habitsDone} of ${progress.tasksTotal + progress.habitsTotal} commitments complete',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppConstants.spacing4),
                Text(
                  'Tasks ${progress.tasksDone}/${progress.tasksTotal}  ·  Habits ${progress.habitsDone}/${progress.habitsTotal}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) =>
      LockinSectionHeading(title: title, action: action, onAction: onAction);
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
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Row(
      children: [
        SizedBox(
          width: 44,
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).colorScheme.primaryContainer,
                    Theme.of(context).colorScheme.surfaceContainerHigh,
                  ],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                '${selection.position}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        Checkbox(
          value: task.isCompleted,
          onChanged: (value) => onToggle(value ?? false),
          semanticLabel: 'Complete ${task.commitment.title}',
        ),
        Expanded(
          child: Text(
            task.commitment.title,
            style: TextStyle(
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Move up',
          onPressed: onUp,
          icon: const Icon(Icons.arrow_upward),
        ),
        IconButton(
          tooltip: 'Move down',
          onPressed: onDown,
          icon: const Icon(Icons.arrow_downward),
        ),
        IconButton(
          tooltip: 'Remove from Top 3',
          onPressed: onRemove,
          icon: const Icon(Icons.close),
        ),
      ],
    ),
  );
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
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Row(
      children: [
        Checkbox(
          value: item.isCompleted,
          onChanged: (_) => onToggle(),
          semanticLabel: 'Complete ${item.commitment.title}',
        ),
        Expanded(
          child: Text(
            item.commitment.title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: overdue ? Theme.of(context).colorScheme.error : null,
              decoration: item.isCompleted ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
        if (overdue)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Icon(
              Icons.warning_amber_rounded,
              color: Theme.of(context).colorScheme.error,
              semanticLabel: 'Overdue',
            ),
          ),
      ],
    ),
  );
}

class _TodayStreak extends ConsumerWidget {
  const _TodayStreak({required this.id, required this.today});
  final String id;
  final CalendarDate today;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(habitStreakProvider((id: id, today: today)));
    return Text(
      '${streak.current} day streak',
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}

class _Subheading extends StatelessWidget {
  const _Subheading({required this.title, this.color});
  final String title;
  final Color? color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 10, 16, 4),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color),
      ),
    ),
  );
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
  );
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({
    required this.text,
    required this.action,
    required this.onAction,
  });
  final String text;
  final String action;
  final VoidCallback onAction;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text),
        TextButton.icon(
          onPressed: onAction,
          icon: const Icon(Icons.add),
          label: Text(action),
        ),
      ],
    ),
  );
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: TextButton.icon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh),
      label: const Text('Could not load this section. Retry'),
    ),
  );
}
