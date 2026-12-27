// Weekly activity summary, saved reflections, and next-week priorities.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_layout.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/utils/pluralize.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../application/weekly_review_providers.dart';
import '../domain/weekly_review.dart';
import '../domain/weekly_review_stats.dart';

/// Minimum height of one summary-grid cell from COMPONENTS.md section 16.
const double _metricCellMinHeight = 88;

/// Minimum height of a multiline reflection field from FOUNDATIONS.md 4.3.
const double _reflectionFieldMinHeight = 96;

/// Number column width in the priorities list from COMPONENTS.md section 16.
const double _priorityNumberWidth = 32;

/// Minimum height of a priority row from COMPONENTS.md section 16.
const double _priorityRowMinHeight = 56;

/// Width below which the reflection save action spans the content edge.
const double _compactSaveRowWidth = 400;

/// Text scale at which the save action stacks above its status text.
const double _stackedSaveTextScale = 1.5;

/// Dedicated weekly review and planning screen.
class WeeklyReviewScreen extends ConsumerStatefulWidget {
  /// Creates the review screen.
  const WeeklyReviewScreen({super.key});

  @override
  ConsumerState<WeeklyReviewScreen> createState() => _WeeklyReviewScreenState();
}

enum _PriorityAction { edit, moveUp, moveDown, delete }

final class _SummaryMetric {
  const _SummaryMetric({required this.label, required this.value, this.detail});

  final String label;
  final String value;
  final String? detail;
}

class _WeeklyReviewScreenState extends ConsumerState<WeeklyReviewScreen> {
  final _winsController = TextEditingController();
  final _improvementsController = TextEditingController();
  bool _reflectionEdited = false;
  bool _reflectionSaved = false;
  bool _exiting = false;
  CalendarDate? _reflectionWeek;

  @override
  void dispose() {
    _winsController.dispose();
    _improvementsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final week = ref.watch(selectedReviewWeekProvider);
    final review = ref.watch(weeklyReviewProvider(week));
    final priorities = ref.watch(weeklyPrioritiesProvider(week));
    final stats = ref.watch(weeklyReviewStatsProvider);
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final weekRange = (from: week, to: week.addDays(6));
    final today = ref.watch(todayProvider);
    final currentMonday = today.addDays(1 - today.weekday);
    final isCurrentWeek = week == currentMonday;

    if (_reflectionWeek != week) {
      _reflectionWeek = week;
      _reflectionEdited = false;
      _reflectionSaved = false;
    }
    review.whenData((value) {
      _reflectionSaved = value != null;
      if (!_reflectionEdited) _setReflection(value);
    });

    return PopScope(
      canPop: !_reflectionEdited,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleExit(week);
      },
      child: LockinPage(
        contentWidth: LockinPageContentWidth.reading,
        bottomClearance: LockinPageBottomClearance.fullScreen,
        header: const LockinPageHeader(title: 'Weekly review'),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _WeekNavigation(
              week: week,
              isCurrent: isCurrentWeek,
              onPrevious: () => _changeWeek(
                week,
                ref.read(selectedReviewWeekProvider.notifier).previous,
              ),
              onNext: week < currentMonday
                  ? () => _changeWeek(
                      week,
                      ref.read(selectedReviewWeekProvider.notifier).next,
                    )
                  : null,
              onCurrent: () => _changeWeek(
                week,
                ref.read(selectedReviewWeekProvider.notifier).current,
              ),
            ),
            const LockinSectionHeading(title: 'Your week at a glance'),
            stats.when(
              loading: () => const _SummarySkeleton(),
              error: (error, _) => LockinEmptyState(
                key: const ValueKey<String>('weekly-review-stats-error'),
                icon: Icons.error_outline,
                title: 'Weekly activity could not load',
                message: 'Try loading your weekly activity again.',
                actionLabel: 'Retry',
                onAction: () {
                  lockinHaptic(
                    enabled: haptics,
                    kind: LockinHapticKind.selection,
                  );
                  ref.invalidate(weeklyCompletionsProvider(weekRange));
                  ref.invalidate(weeklyFocusSessionsProvider(weekRange));
                  ref.invalidate(weeklyCommitmentsProvider);
                  ref.invalidate(weeklyReviewStatsProvider);
                },
                danger: true,
              ),
              data: (value) => _WeekSummary(stats: value),
            ),
            const LockinSectionHeading(title: 'Reflect on your week'),
            review.when(
              loading: () => const _ReflectionSkeleton(),
              error: (error, _) => LockinEmptyState(
                key: const ValueKey<String>('weekly-review-reflections-error'),
                icon: Icons.error_outline,
                title: 'Reflections could not load',
                message: 'Try loading your saved reflections again.',
                actionLabel: 'Retry',
                onAction: () {
                  lockinHaptic(
                    enabled: haptics,
                    kind: LockinHapticKind.selection,
                  );
                  ref.invalidate(weeklyReviewProvider(week));
                },
                danger: true,
              ),
              data: (_) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ReflectionPromptField(
                    prompt: 'What went well?',
                    hint: 'Write down the wins you want to remember.',
                    controller: _winsController,
                    fieldKey: const ValueKey<String>(
                      'weekly-review-wins-field',
                    ),
                    onChanged: _onReflectionChanged,
                  ),
                  const SizedBox(height: LockinSpacing.space6),
                  _ReflectionPromptField(
                    prompt: 'What could be improved?',
                    hint: 'Note what you want to try differently.',
                    controller: _improvementsController,
                    fieldKey: const ValueKey<String>(
                      'weekly-review-improvements-field',
                    ),
                    onChanged: _onReflectionChanged,
                  ),
                  const SizedBox(height: LockinSpacing.space4),
                  _SaveReflectionRow(
                    status: _reflectionEdited
                        ? 'Unsaved changes'
                        : _reflectionSaved
                        ? 'Saved'
                        : null,
                    onSave: () => _saveReflection(week),
                  ),
                ],
              ),
            ),
            const LockinSectionHeading(title: "Next week's priorities"),
            Text(
              'Choose a few things to focus on. They stay here and are not added as tasks.',
              style: Theme.of(context)
                  .extension<LockinTypography>()!
                  .bodyM
                  .copyWith(
                    color: Theme.of(context)
                        .extension<LockinColors>()!
                        .inkSecondary,
                  ),
            ),
            const SizedBox(height: LockinSpacing.space4),
            priorities.when(
              loading: () => const _PrioritiesSkeleton(),
              error: (error, _) => LockinEmptyState(
                key: const ValueKey<String>('weekly-review-priorities-error'),
                icon: Icons.error_outline,
                title: 'Priorities could not load',
                message: "Try loading this week's priorities again.",
                actionLabel: 'Retry',
                onAction: () {
                  lockinHaptic(
                    enabled: haptics,
                    kind: LockinHapticKind.selection,
                  );
                  ref.invalidate(weeklyPrioritiesProvider(week));
                },
                danger: true,
              ),
              data: (items) => items.isEmpty
                  ? const LockinEmptyState(
                      key: ValueKey<String>('weekly-review-priorities-empty'),
                      icon: Icons.format_list_numbered,
                      title: 'No priorities saved for this week yet.',
                    )
                  : _PriorityList(
                      items: items,
                      haptics: haptics,
                      onToggle: (priority, completed) =>
                          _togglePriority(priority, completed, haptics),
                      onEdit: (priority) => _openPriorityDialog(
                        week,
                        haptics: haptics,
                        priority: priority,
                      ),
                      onDelete: (priority) =>
                          _confirmDeletePriority(priority, haptics),
                      onReorder: (priority, delta) => _reorderPriority(
                        week,
                        items,
                        priority,
                        delta,
                        haptics,
                      ),
                    ),
            ),
            const SizedBox(height: LockinSpacing.space4),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: const ValueKey<String>('weekly-review-add-priority'),
                onPressed: () => _openPriorityDialog(week, haptics: haptics),
                icon: const Icon(Icons.add, size: LockinDimensions.iconControl),
                label: const Text('Add a priority'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _setReflection(WeeklyReview? review) {
    final wins = review?.wins ?? '';
    final improvements = review?.improvements ?? '';
    if (_winsController.text != wins) _winsController.text = wins;
    if (_improvementsController.text != improvements) {
      _improvementsController.text = improvements;
    }
  }

  void _onReflectionChanged(String _) {
    if (_reflectionEdited) return;
    setState(() => _reflectionEdited = true);
  }

  Future<bool> _saveReflection(CalendarDate week, {bool notify = true}) async {
    try {
      await ref
          .read(weeklyReviewRepositoryProvider)
          .saveReflection(
            week,
            _winsController.text,
            _improvementsController.text,
          );
      if (!mounted) return false;
      setState(() {
        _reflectionEdited = false;
        _reflectionSaved = true;
      });
      if (notify) {
        lockinHaptic(
          enabled: ref.read(interactionPreferencesProvider).hapticsEnabled,
          success: true,
        );
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Reflections saved.')));
      }
      return true;
    } catch (_) {
      if (mounted && notify) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save reflections. Try again.'),
          ),
        );
      }
      return false;
    }
  }

  Future<void> _handleExit(CalendarDate week) async {
    if (_exiting) return;
    _exiting = true;
    final saved = await _saveReflection(week, notify: false);
    _exiting = false;
    if (!mounted) return;
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save reflections. Try again.')),
      );
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _changeWeek(CalendarDate week, VoidCallback change) async {
    if (_reflectionEdited && !await _saveReflection(week, notify: false)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save reflections. Your edits are still here.',
            ),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    lockinHaptic(
      enabled: ref.read(interactionPreferencesProvider).hapticsEnabled,
      kind: LockinHapticKind.selection,
    );
    change();
  }

  Future<void> _openPriorityDialog(
    CalendarDate week, {
    required bool haptics,
    WeeklyPriority? priority,
  }) async {
    lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
    final controller = TextEditingController(text: priority?.title ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(priority == null ? 'Add a priority' : 'Edit priority'),
        content: TextField(
          key: const ValueKey<String>('weekly-review-priority-field'),
          controller: controller,
          autofocus: true,
          maxLength: 160,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'What matters next week?',
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey<String>('weekly-review-priority-cancel'),
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey<String>('weekly-review-priority-save'),
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.trim().isEmpty) return;
    if (!mounted) return;
    try {
      final repository = ref.read(weeklyReviewRepositoryProvider);
      if (priority == null) {
        await repository.addPriority(week, value);
      } else {
        await repository.updatePriority(priority.id, value);
      }
      if (!mounted) return;
      lockinHaptic(enabled: haptics, success: true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              priority == null
                  ? 'Could not save this priority.'
                  : 'Could not update this priority.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _togglePriority(
    WeeklyPriority priority,
    bool completed,
    bool haptics,
  ) async {
    lockinHaptic(enabled: haptics, success: completed);
    await _runPriorityAction(
      () => ref
          .read(weeklyReviewRepositoryProvider)
          .setPriorityCompleted(priority.id, completed),
      'Could not update this priority.',
    );
  }

  Future<void> _reorderPriority(
    CalendarDate week,
    List<WeeklyPriority> items,
    WeeklyPriority priority,
    int delta,
    bool haptics,
  ) async {
    final index = items.indexWhere((item) => item.id == priority.id);
    final target = index + delta;
    if (index < 0 || target < 0 || target >= items.length) return;
    final ids = [for (final item in items) item.id];
    final moved = ids.removeAt(index);
    ids.insert(target, moved);
    lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
    await _runPriorityAction(
      () =>
          ref.read(weeklyReviewRepositoryProvider).reorderPriorities(week, ids),
      'Could not reorder priorities.',
    );
  }

  Future<void> _confirmDeletePriority(
    WeeklyPriority priority,
    bool haptics,
  ) async {
    lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
    final colors = Theme.of(context).extension<LockinColors>()!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: const Text('Delete priority?'),
        content: Text('“${priority.title}” will be removed from this review.'),
        actions: [
          TextButton(
            key: const ValueKey<String>('weekly-review-priority-delete-cancel'),
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          Padding(
            padding: const EdgeInsets.only(left: LockinSpacing.space2),
            child: FilledButton(
              key: const ValueKey<String>(
                'weekly-review-priority-delete-confirm',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: colors.danger,
                foregroundColor: colors.onDanger,
              ),
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Delete'),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref
          .read(weeklyReviewRepositoryProvider)
          .deletePriority(priority.id);
      if (!mounted) return;
      lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete this priority.')),
        );
      }
    }
  }

  Future<void> _runPriorityAction(
    Future<void> Function() action,
    String errorMessage,
  ) async {
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    }
  }
}

class _WeekNavigation extends StatelessWidget {
  const _WeekNavigation({
    required this.week,
    required this.isCurrent,
    required this.onPrevious,
    required this.onNext,
    required this.onCurrent,
  });

  final CalendarDate week;
  final bool isCurrent;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onCurrent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final end = week.addDays(6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              key: const ValueKey<String>('weekly-review-previous-week'),
              tooltip: 'Previous week',
              onPressed: onPrevious,
              icon: const Icon(
                Icons.chevron_left,
                size: LockinDimensions.iconNavigation,
              ),
            ),
            Expanded(
              child: Text(
                '${week.format()} – ${end.format()}',
                key: const ValueKey<String>('weekly-review-week-range'),
                textAlign: TextAlign.center,
                style: typography.bodyS.copyWith(color: colors.inkSecondary),
              ),
            ),
            IconButton(
              key: const ValueKey<String>('weekly-review-next-week'),
              tooltip: 'Next week',
              onPressed: onNext,
              icon: const Icon(
                Icons.chevron_right,
                size: LockinDimensions.iconNavigation,
              ),
            ),
          ],
        ),
        if (!isCurrent)
          Center(
            child: TextButton(
              key: const ValueKey<String>('weekly-review-this-week'),
              onPressed: onCurrent,
              child: const Text('This week'),
            ),
          ),
      ],
    );
  }
}

class _WeekSummary extends StatelessWidget {
  const _WeekSummary({required this.stats});

  final WeeklyReviewStats stats;

  @override
  Widget build(BuildContext context) {
    final hasActivity =
        stats.tasksCompleted +
            stats.habitCompletions +
            stats.completedFocusSessions >
        0;
    if (!hasActivity) {
      return const LockinEmptyState(
        key: ValueKey<String>('weekly-review-empty-week'),
        icon: Icons.insights_outlined,
        title: 'A quiet week is still part of the process.',
        message: 'When you complete tasks, habits, or focus sessions, they will show up here.',
      );
    }
    final bestDay = stats.bestDay?.format() ?? '—';
    final activityItems = stats.tasksCompleted + stats.habitCompletions;
    final metrics = <_SummaryMetric>[
      _SummaryMetric(label: 'Tasks', value: '${stats.tasksCompleted}'),
      _SummaryMetric(label: 'Habit days', value: '${stats.habitCompletions}'),
      _SummaryMetric(
        label: 'Focus time',
        value: _duration(stats.totalFocusSeconds),
        detail: 'Focus sessions: ${stats.completedFocusSessions}',
      ),
      _SummaryMetric(
        label: 'Best day',
        value: bestDay,
        detail: 'Activity items: $activityItems',
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryGrid(metrics: metrics),
        const LockinSectionHeading(title: 'Daily breakdown'),
        _DailyBreakdown(stats: stats),
      ],
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.metrics});

  final List<_SummaryMetric> metrics;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final windowClass = LockinLayout.of(context).windowClass;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final largeText = textScale >= _stackedSaveTextScale;
    final columns = largeText
        ? (windowClass == LockinWindowClass.compact ? 1 : 2)
        : (windowClass == LockinWindowClass.expanded ? 4 : 2);
    final rows = <TableRow>[];
    for (var start = 0; start < metrics.length; start += columns) {
      rows.add(
        TableRow(
          children: [
            for (var offset = 0; offset < columns; offset++)
              if (start + offset < metrics.length)
                _SummaryCell(metric: metrics[start + offset])
              else
                const SizedBox(height: _metricCellMinHeight),
          ],
        ),
      );
    }
    return Table(
      key: const ValueKey<String>('weekly-review-summary-grid'),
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

class _SummaryCell extends StatelessWidget {
  const _SummaryCell({required this.metric});

  final _SummaryMetric metric;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _metricCellMinHeight),
      child: Padding(
        padding: const EdgeInsets.all(LockinSpacing.space3),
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

class _MetricText extends StatelessWidget {
  const _MetricText({required this.metric});

  final _SummaryMetric metric;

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
          style: typography.numericM.copyWith(color: colors.ink),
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

String _metricSemantics(_SummaryMetric metric) =>
    '${metric.label}: ${metric.value}'
    '${metric.detail == null ? '' : '. ${metric.detail}'}';

class _DailyBreakdown extends StatelessWidget {
  const _DailyBreakdown({required this.stats});

  final WeeklyReviewStats stats;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final bestDay = stats.bestDay?.format() ?? '—';
    final maxActivity = stats.days.fold<int>(1, (maximum, day) {
      final value = day.tasks + day.habits;
      return value > maximum ? value : maximum;
    });
    final totalActivity = stats.days.fold<int>(
      0,
      (sum, day) => sum + day.tasks + day.habits,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Daily breakdown over ${stats.days.length} ${pluralize(stats.days.length, 'day')}: '
          '$totalActivity task and habit ${pluralize(totalActivity, 'item')}. Best day: $bestDay.',
          key: const ValueKey<String>('weekly-review-daily-summary'),
          style: typography.bodyS.copyWith(color: colors.inkSecondary),
        ),
        const SizedBox(height: LockinSpacing.space3),
        Column(
          key: const ValueKey<String>('weekly-review-daily-breakdown'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < stats.days.length; index++) ...[
              if (index > 0) _Hairline(color: colors.border),
              _DailyRow(day: stats.days[index], maxActivity: maxActivity),
            ],
          ],
        ),
      ],
    );
  }
}

class _DailyRow extends StatelessWidget {
  const _DailyRow({required this.day, required this.maxActivity});

  final WeeklyDayStats day;
  final int maxActivity;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final activity = day.tasks + day.habits;
    final ratio = (activity / maxActivity).clamp(0.0, 1.0).toDouble();
    final focus = _duration(day.focusSeconds);
    final date = day.date.format();
    return Semantics(
      key: ValueKey<String>('weekly-review-day-$date'),
      container: true,
      label:
          '$date, ${day.tasks} ${pluralize(day.tasks, 'task')}, ${day.habits} habit ${pluralize(day.habits, 'day')}, $focus focus',
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _priorityRowMinHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: LockinSpacing.space3,
                  runSpacing: LockinSpacing.space1,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      date,
                      style: typography.titleS.copyWith(color: colors.ink),
                    ),
                    Text(
                      'Tasks ${day.tasks}',
                      style: typography.bodyS.copyWith(
                        color: colors.inkSecondary,
                      ),
                    ),
                    Text(
                      'Habits ${day.habits}',
                      style: typography.bodyS.copyWith(
                        color: colors.inkSecondary,
                      ),
                    ),
                    Text(
                      'Focus $focus',
                      style: typography.bodyS.copyWith(
                        color: colors.inkSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LockinSpacing.space2),
                LinearProgressIndicator(
                  value: ratio,
                  minHeight: LockinSpacing.indicatorHeight,
                  color: colors.ink,
                  backgroundColor: colors.surfaceMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReflectionPromptField extends StatelessWidget {
  const _ReflectionPromptField({
    required this.prompt,
    required this.hint,
    required this.controller,
    required this.fieldKey,
    required this.onChanged,
  });

  final String prompt;
  final String hint;
  final TextEditingController controller;
  final Key fieldKey;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            prompt,
            style: typography.displayM.copyWith(color: colors.ink),
          ),
        ),
        const SizedBox(height: LockinSpacing.space2),
        Semantics(
          label: prompt,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: _reflectionFieldMinHeight,
            ),
            child: TextField(
              key: fieldKey,
              controller: controller,
              onChanged: onChanged,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              style: typography.bodyL.copyWith(color: colors.ink),
              cursorColor: colors.ink,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: typography.bodyL.copyWith(
                  color: colors.inputPlaceholder,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SaveReflectionRow extends StatelessWidget {
  const _SaveReflectionRow({required this.status, required this.onSave});

  final String? status;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final statusWidget = status == null
        ? null
        : Text(
            status!,
            key: const ValueKey<String>('weekly-review-reflection-status'),
            style: typography.bodyS.copyWith(color: colors.inkSecondary),
          );
    final saveButton = FilledButton(
      key: const ValueKey<String>('weekly-review-save-reflections'),
      onPressed: onSave,
      child: const Text('Save reflections'),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final stack =
            constraints.maxWidth < _compactSaveRowWidth ||
            textScale >= _stackedSaveTextScale;
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (statusWidget != null) ...[
                Align(alignment: Alignment.centerLeft, child: statusWidget),
                const SizedBox(height: LockinSpacing.space2),
              ],
              saveButton,
            ],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (statusWidget != null) ...[
              Flexible(child: statusWidget),
              const SizedBox(width: LockinSpacing.space3),
            ],
            saveButton,
          ],
        );
      },
    );
  }
}

class _PriorityList extends StatelessWidget {
  const _PriorityList({
    required this.items,
    required this.haptics,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onReorder,
  });

  final List<WeeklyPriority> items;
  final bool haptics;
  final void Function(WeeklyPriority priority, bool completed) onToggle;
  final ValueChanged<WeeklyPriority> onEdit;
  final ValueChanged<WeeklyPriority> onDelete;
  final void Function(WeeklyPriority priority, int delta) onReorder;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return Column(
      key: const ValueKey<String>('weekly-review-priority-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Hairline(color: colors.border),
        for (var index = 0; index < items.length; index++) ...[
          _PriorityRow(
            index: index,
            item: items[index],
            canMoveUp: index > 0,
            canMoveDown: index < items.length - 1,
            onToggle: (completed) => onToggle(items[index], completed),
            onAction: (action) {
              switch (action) {
                case _PriorityAction.edit:
                  onEdit(items[index]);
                case _PriorityAction.moveUp:
                  onReorder(items[index], -1);
                case _PriorityAction.moveDown:
                  onReorder(items[index], 1);
                case _PriorityAction.delete:
                  onDelete(items[index]);
              }
            },
          ),
          _Hairline(color: colors.border),
        ],
      ],
    );
  }
}

class _PriorityRow extends StatelessWidget {
  const _PriorityRow({
    required this.index,
    required this.item,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onToggle,
    required this.onAction,
  });

  final int index;
  final WeeklyPriority item;
  final bool canMoveUp;
  final bool canMoveDown;
  final ValueChanged<bool> onToggle;
  final ValueChanged<_PriorityAction> onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final menuStyle = Theme.of(context).textTheme.bodyMedium;
    return ConstrainedBox(
      key: ValueKey<String>('weekly-review-priority-${item.id}'),
      constraints: const BoxConstraints(minHeight: _priorityRowMinHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space2),
        child: Row(
          children: [
            SizedBox(
              key: ValueKey<String>('weekly-review-priority-number-${item.id}'),
              width: _priorityNumberWidth,
              child: Text(
                '${index + 1}',
                style: typography.labelL.copyWith(
                  color: colors.inkSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: LockinSpacing.space2),
            SizedBox.square(
              dimension: LockinDimensions.touchTarget,
              child: Checkbox(
                value: item.completed,
                semanticLabel: item.completed
                    ? 'Mark ${item.title} open'
                    : 'Complete ${item.title}',
                onChanged: (value) => onToggle(value ?? false),
              ),
            ),
            Expanded(
              child: Text(
                item.title,
                style: typography.bodyL.copyWith(
                  color: item.completed ? colors.inkSecondary : colors.ink,
                  decoration: item.completed
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),
            PopupMenuButton<_PriorityAction>(
              key: ValueKey<String>('weekly-review-priority-menu-${item.id}'),
              tooltip: 'Priority actions',
              constraints: const BoxConstraints(
                minWidth: LockinDimensions.touchTarget,
                minHeight: LockinDimensions.touchTarget,
              ),
              icon: Icon(
                Icons.more_vert,
                size: LockinDimensions.iconControl,
                color: colors.inkSecondary,
              ),
              padding: const EdgeInsets.all(LockinSpacing.space3),
              onSelected: onAction,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: _PriorityAction.edit,
                  child: Text('Edit'),
                ),
                PopupMenuItem(
                  value: _PriorityAction.moveUp,
                  enabled: canMoveUp,
                  child: const Text('Move up'),
                ),
                PopupMenuItem(
                  value: _PriorityAction.moveDown,
                  enabled: canMoveDown,
                  child: const Text('Move down'),
                ),
                PopupMenuItem(
                  value: _PriorityAction.delete,
                  child: Text(
                    'Delete',
                    style: menuStyle?.copyWith(color: colors.danger),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummarySkeleton extends StatelessWidget {
  const _SummarySkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      key: ValueKey<String>('weekly-review-stats-skeleton'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummarySkeletonGrid(),
        SizedBox(height: LockinSpacing.space8),
        Align(
          alignment: Alignment.centerLeft,
          child: LockinSkeleton(height: 24, width: 180),
        ),
        SizedBox(height: LockinSpacing.space3),
        Align(
          alignment: Alignment.centerLeft,
          child: LockinSkeleton(height: 14, width: 220),
        ),
        SizedBox(height: LockinSpacing.space3),
        LockinSkeleton(height: 64),
        SizedBox(height: LockinSpacing.space2),
        LockinSkeleton(height: 64),
      ],
    );
  }
}

class _SummarySkeletonGrid extends StatelessWidget {
  const _SummarySkeletonGrid();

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

class _ReflectionSkeleton extends StatelessWidget {
  const _ReflectionSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      key: ValueKey<String>('weekly-review-reflection-skeleton'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: LockinSkeleton(height: 26, width: 210),
        ),
        SizedBox(height: LockinSpacing.space2),
        LockinSkeleton(height: _reflectionFieldMinHeight),
        SizedBox(height: LockinSpacing.space6),
        Align(
          alignment: Alignment.centerLeft,
          child: LockinSkeleton(height: 26, width: 230),
        ),
        SizedBox(height: LockinSpacing.space2),
        LockinSkeleton(height: _reflectionFieldMinHeight),
        SizedBox(height: LockinSpacing.space4),
        Align(
          alignment: Alignment.centerRight,
          child: LockinSkeleton(
            height: LockinDimensions.minButtonHeight,
            width: 160,
          ),
        ),
      ],
    );
  }
}

class _PrioritiesSkeleton extends StatelessWidget {
  const _PrioritiesSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      key: ValueKey<String>('weekly-review-priorities-skeleton'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PrioritiesSkeletonRow(),
        SizedBox(height: LockinSpacing.space2),
        _PrioritiesSkeletonRow(),
      ],
    );
  }
}

class _PrioritiesSkeletonRow extends StatelessWidget {
  const _PrioritiesSkeletonRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        LockinSkeleton(height: 24, width: 24),
        SizedBox(width: LockinSpacing.space3),
        Expanded(child: LockinSkeleton(height: 20)),
        SizedBox(width: LockinSpacing.space3),
        LockinSkeleton(height: 24, width: 24),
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

String _duration(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  return hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
}
