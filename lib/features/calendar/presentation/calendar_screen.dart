// Smart monthly, weekly, and daily task and habit calendar.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/domain/calendar_date.dart';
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
import '../../habits/application/habit_streak_controller.dart';
import '../../habits/application/habits_providers.dart';
import '../../habits/domain/habit_item.dart';
import '../../tasks/application/tasks_providers.dart';
import '../../tasks/domain/task_item.dart';
import '../../today/application/today_providers.dart';
import '../application/calendar_providers.dart';

/// Diameter of neutral activity dots in a calendar day cell (2-6px rule).
const double _activityMarkerSize = 4;

/// Gap between task and habit activity dots.
const double _activityMarkerGap = 2;

/// Divider inset to the text start after a 48px checkbox and 4px gap.
const double _agendaDividerInset =
    LockinDimensions.touchTarget + LockinSpacing.space1;

/// Text scale at which the Today action wraps beneath the month row.
const double _stackedNavigationTextScale = 1.5;

/// Short Quiet Ledger `motionBase` duration for the month fade.
const Duration _calendarMotionBase = Duration(milliseconds: 180);

/// Smart monthly, weekly, and daily task and habit calendar.
class CalendarScreen extends ConsumerWidget {
  /// Creates the calendar screen.
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(calendarSelectedDateProvider);
    final view = ref.watch(calendarViewProvider);
    final today = ref.watch(todayProvider);
    final tasks = ref.watch(calendarTasksProvider);
    final habits = ref.watch(calendarHabitsProvider);
    final interactions = ref.watch(interactionPreferencesProvider);
    final haptics = interactions.hapticsEnabled;
    final reduceMotion =
        interactions.reduceMotion || MediaQuery.disableAnimationsOf(context);
    final motionDuration = reduceMotion
        ? Duration.zero
        : lockinAnimationDuration(context, _calendarMotionBase);

    return LockinPage(
      contentWidth: LockinPageContentWidth.reading,
      bottomClearance: LockinPageBottomClearance.fullScreen,
      appBarActions: [
        IconButton(
          key: const ValueKey<String>('calendar-add-task'),
          tooltip: 'Add task',
          onPressed: () {
            context.push('${RoutePaths.taskNewPath}?due=${selected.format()}');
          },
          icon: const Icon(Icons.add, size: LockinDimensions.iconNavigation),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CalendarPageTitle(),
          if (tasks.isLoading || habits.isLoading)
            const _CalendarSkeleton()
          else if (tasks.hasError || habits.hasError)
            LockinEmptyState(
              key: const ValueKey<String>('calendar-error'),
              icon: Icons.error_outline,
              title: 'Calendar could not load',
              actionLabel: 'Retry',
              onAction: () {
                lockinHaptic(
                  enabled: haptics,
                  kind: LockinHapticKind.selection,
                );
                ref.invalidate(allActiveTaskItemsProvider);
                ref.invalidate(activeHabitsProvider);
              },
              danger: true,
            )
          else ...[
            _CalendarHeader(selected: selected, view: view, today: today),
            const SizedBox(height: LockinSpacing.space3),
            _CalendarViewControl(view: view),
            const SizedBox(height: LockinSpacing.space3),
            AnimatedSwitcher(
              duration: motionDuration,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: KeyedSubtree(
                key: ValueKey<String>(
                  'calendar-content-${view.name}-'
                  '${selected.year}-${selected.month}',
                ),
                child: switch (view) {
                  CalendarView.month => _MonthView(
                    selected: selected,
                    today: today,
                    tasks: tasks.value ?? const <TaskItem>[],
                    habits: habits.value ?? const <HabitItem>[],
                  ),
                  CalendarView.week => _WeekView(
                    selected: selected,
                    today: today,
                    tasks: tasks.value ?? const <TaskItem>[],
                    habits: habits.value ?? const <HabitItem>[],
                  ),
                  CalendarView.day => _DayAgenda(
                    selected: selected,
                    today: today,
                    tasks: tasks.value ?? const <TaskItem>[],
                    habits: habits.value ?? const <HabitItem>[],
                  ),
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CalendarPageTitle extends StatelessWidget {
  const _CalendarPageTitle();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final topPadding =
        LockinLayout.of(context).windowClass == LockinWindowClass.compact
        ? LockinSpacing.space5
        : LockinSpacing.space6;
    return Padding(
      padding: EdgeInsets.only(top: topPadding, bottom: LockinSpacing.space4),
      child: Semantics(
        header: true,
        child: Text(
          'Calendar',
          style: typography.displayL.copyWith(color: colors.ink),
        ),
      ),
    );
  }
}

class _CalendarHeader extends ConsumerWidget {
  const _CalendarHeader({
    required this.selected,
    required this.view,
    required this.today,
  });

  final CalendarDate selected;
  final CalendarView view;
  final CalendarDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final title = view == CalendarView.month
        ? '${_monthName(selected.month)} ${selected.year}'
        : selected.format();
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    void changeMonth(VoidCallback change) {
      lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
      change();
    }

    final titleRow = Row(
      children: [
        IconButton(
          key: const ValueKey<String>('calendar-previous-month'),
          tooltip: 'Previous',
          onPressed: () => changeMonth(
            ref.read(calendarSelectedDateProvider.notifier).previousMonth,
          ),
          icon: const Icon(
            Icons.chevron_left,
            size: LockinDimensions.iconNavigation,
          ),
        ),
        Expanded(
          child: Text(
            title,
            key: const ValueKey<String>('calendar-period-title'),
            textAlign: TextAlign.center,
            style: typography.titleM.copyWith(color: colors.ink),
          ),
        ),
        IconButton(
          key: const ValueKey<String>('calendar-next-month'),
          tooltip: 'Next',
          onPressed: () => changeMonth(
            ref.read(calendarSelectedDateProvider.notifier).nextMonth,
          ),
          icon: const Icon(
            Icons.chevron_right,
            size: LockinDimensions.iconNavigation,
          ),
        ),
      ],
    );
    final todayButton = Tooltip(
      message: 'Return to today',
      child: TextButton(
        key: const ValueKey<String>('calendar-jump-today'),
        onPressed: () => changeMonth(
          () => ref.read(calendarSelectedDateProvider.notifier).select(today),
        ),
        child: const Text('Today'),
      ),
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: LockinDimensions.touchTarget,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (textScale >= _stackedNavigationTextScale) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                titleRow,
                Align(alignment: Alignment.centerRight, child: todayButton),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: titleRow),
              todayButton,
            ],
          );
        },
      ),
    );
  }
}

class _CalendarViewControl extends ConsumerWidget {
  const _CalendarViewControl({required this.view});

  final CalendarView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    return SingleChildScrollView(
      key: const ValueKey<String>('calendar-view-scroll'),
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: LockinDimensions.touchTarget,
        ),
        child: SegmentedButton<CalendarView>(
          key: const ValueKey<String>('calendar-view-selector'),
          showSelectedIcon: false,
          segments: const [
            ButtonSegment<CalendarView>(
              value: CalendarView.month,
              label: Text('Month'),
            ),
            ButtonSegment<CalendarView>(
              value: CalendarView.week,
              label: Text('Week'),
            ),
            ButtonSegment<CalendarView>(
              value: CalendarView.day,
              label: Text('Day'),
            ),
          ],
          selected: {view},
          onSelectionChanged: (values) {
            if (values.isEmpty) return;
            final next = values.first;
            if (next == view) return;
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
            ref.read(calendarViewProvider.notifier).select(next);
          },
        ),
      ),
    );
  }
}

class _MonthView extends StatelessWidget {
  const _MonthView({
    required this.selected,
    required this.today,
    required this.tasks,
    required this.habits,
  });

  final CalendarDate selected;
  final CalendarDate today;
  final List<TaskItem> tasks;
  final List<HabitItem> habits;

  @override
  Widget build(BuildContext context) {
    final first = CalendarDate(selected.year, selected.month, 1);
    final gridStart = first.addDays(1 - first.weekday);
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final label in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: typography.overline.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: LockinSpacing.space2),
        Column(
          key: const ValueKey<String>('calendar-month-grid'),
          children: [
            for (var week = 0; week < 6; week++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var weekday = 0; weekday < 7; weekday++)
                      Expanded(
                        child: _MonthDay(
                          date: gridStart.addDays(week * 7 + weekday),
                          month: selected.month,
                          selected: selected,
                          today: today,
                          tasks: tasks,
                          habits: habits,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _MonthDay extends ConsumerWidget {
  const _MonthDay({
    required this.date,
    required this.month,
    required this.selected,
    required this.today,
    required this.tasks,
    required this.habits,
  });

  final CalendarDate date;
  final int month;
  final CalendarDate selected;
  final CalendarDate today;
  final List<TaskItem> tasks;
  final List<HabitItem> habits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskCount = tasks
        .where((item) => item.commitment.dueDate == date)
        .length;
    final habitCount = habits
        .where((item) => habitDueOnDate(item, date))
        .length;
    final itemCount = taskCount + habitCount;
    final isSelected = date == selected;
    final isToday = date == today;
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final label =
        '${_weekdayName(date.weekday)}, ${date.day} '
        '${_monthName(date.month)} ${date.year}, '
        '$itemCount ${itemCount == 1 ? 'item' : 'items'}'
        '${isSelected ? ', selected' : ''}${isToday ? ', today' : ''}';
    final dayStyle = (isSelected ? typography.labelL : typography.bodyM)
        .copyWith(
          color: isSelected
              ? colors.canvas
              : date.month == month
              ? colors.ink
              : colors.inkTertiary,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    final markerColor = isSelected ? colors.canvas : colors.inkSecondary;

    void selectDay() {
      lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
      ref.read(calendarSelectedDateProvider.notifier).select(date);
      ref.read(calendarViewProvider.notifier).select(CalendarView.day);
    }

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      onTap: selectDay,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? colors.ink : colors.canvas,
        child: InkWell(
          onTap: selectDay,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: LockinDimensions.calendarCellMinHeight,
            ),
            padding: const EdgeInsets.all(LockinSpacing.space1),
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: colors.border,
                  width: LockinSpacing.hairline,
                ),
                bottom: BorderSide(
                  color: colors.border,
                  width: LockinSpacing.hairline,
                ),
              ),
            ),
            foregroundDecoration: isToday
                ? BoxDecoration(
                    border: Border.all(
                      color: isSelected ? colors.canvas : colors.ink,
                      width: LockinSpacing.hairline,
                    ),
                  )
                : null,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${date.day}',
                    textAlign: TextAlign.center,
                    style: dayStyle,
                  ),
                  const SizedBox(height: LockinSpacing.space1),
                  SizedBox(
                    height: _activityMarkerSize,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (taskCount > 0) _ActivityMarker(color: markerColor),
                        if (taskCount > 0 && habitCount > 0)
                          const SizedBox(width: _activityMarkerGap),
                        if (habitCount > 0) _ActivityMarker(color: markerColor),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityMarker extends StatelessWidget {
  const _ActivityMarker({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _activityMarkerSize,
      height: _activityMarkerSize,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class _WeekView extends StatelessWidget {
  const _WeekView({
    required this.selected,
    required this.today,
    required this.tasks,
    required this.habits,
  });

  final CalendarDate selected;
  final CalendarDate today;
  final List<TaskItem> tasks;
  final List<HabitItem> habits;

  @override
  Widget build(BuildContext context) {
    final start = selected.addDays(1 - selected.weekday);
    return Column(
      key: const ValueKey<String>('calendar-week-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _CalendarHairline(),
        for (var index = 0; index < 7; index++)
          _WeekDay(
            key: ValueKey<String>(
              'calendar-week-day-${start.addDays(index).format()}',
            ),
            date: start.addDays(index),
            selected: selected,
            today: today,
            tasks: tasks,
            habits: habits,
          ),
      ],
    );
  }
}

class _WeekDay extends ConsumerWidget {
  const _WeekDay({
    super.key,
    required this.date,
    required this.selected,
    required this.today,
    required this.tasks,
    required this.habits,
  });

  final CalendarDate date;
  final CalendarDate selected;
  final CalendarDate today;
  final List<TaskItem> tasks;
  final List<HabitItem> habits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskCount = tasks
        .where((item) => item.commitment.dueDate == date)
        .length;
    final habitCount = habits
        .where((item) => habitDueOnDate(item, date))
        .length;
    final isSelected = date == selected;
    final isToday = date == today;
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final label =
        '${_weekdayName(date.weekday)}, ${date.day} '
        '${_monthName(date.month)} ${date.year}, '
        '$taskCount ${taskCount == 1 ? 'task' : 'tasks'}, '
        '$habitCount ${habitCount == 1 ? 'habit' : 'habits'}'
        '${isSelected ? ', selected' : ''}${isToday ? ', today' : ''}';

    void selectDay() {
      lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
      ref.read(calendarSelectedDateProvider.notifier).select(date);
      ref.read(calendarViewProvider.notifier).select(CalendarView.day);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          selected: isSelected,
          label: label,
          onTap: selectDay,
          excludeSemantics: true,
          child: InkWell(
            onTap: selectDay,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: LockinDimensions.taskRowMinHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: LockinSpacing.space2,
                ),
                child: Row(
                  children: [
                    Container(
                      width: LockinDimensions.calendarCellMinWidth,
                      height: LockinDimensions.calendarCellMinWidth,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? colors.ink : colors.surfaceMuted,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? colors.canvas
                              : isToday
                              ? colors.ink
                              : colors.border,
                          width: LockinSpacing.hairline,
                        ),
                      ),
                      child: Text(
                        '${date.day}',
                        style: typography.labelL.copyWith(
                          color: isSelected ? colors.canvas : colors.ink,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: LockinSpacing.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _weekdayName(date.weekday),
                            style: typography.bodyL.copyWith(color: colors.ink),
                          ),
                          const SizedBox(height: LockinSpacing.space1),
                          Text(
                            '$taskCount ${pluralize(taskCount, 'task')} · $habitCount ${pluralize(habitCount, 'habit')}',
                            style: typography.bodyS.copyWith(
                              color: colors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: LockinSpacing.space2),
                    ExcludeSemantics(
                      child: Icon(
                        Icons.chevron_right,
                        size: LockinDimensions.iconControl,
                        color: colors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const _CalendarHairline(),
      ],
    );
  }
}

class _DayAgenda extends ConsumerWidget {
  const _DayAgenda({
    required this.selected,
    required this.today,
    required this.tasks,
    required this.habits,
  });

  final CalendarDate selected;
  final CalendarDate today;
  final List<TaskItem> tasks;
  final List<HabitItem> habits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduledTasks = tasks
        .where(
          (item) =>
              item.commitment.dueDate == selected &&
              item.commitment.status.name == 'active',
        )
        .toList();
    final overdueTasks = tasks
        .where(
          (item) =>
              item.commitment.dueDate != null &&
              item.commitment.dueDate! < today &&
              item.commitment.status.name == 'active',
        )
        .toList();
    final dueHabits = habits
        .where((item) => habitDueOnDate(item, selected))
        .toList();
    final timed =
        scheduledTasks
            .where((item) => item.commitment.plannedStartMinutes != null)
            .toList()
          ..sort(
            (a, b) => (a.commitment.plannedStartMinutes ?? 0).compareTo(
              b.commitment.plannedStartMinutes ?? 0,
            ),
          );

    final conflicts = <String>{};
    for (var index = 0; index < timed.length; index++) {
      final first = timed[index].commitment;
      final firstStart = first.plannedStartMinutes!;
      final firstEnd = firstStart + (first.plannedDurationMinutes ?? 30);
      for (
        var otherIndex = index + 1;
        otherIndex < timed.length;
        otherIndex++
      ) {
        final second = timed[otherIndex].commitment;
        final secondStart = second.plannedStartMinutes!;
        final secondEnd = secondStart + (second.plannedDurationMinutes ?? 30);
        if (firstStart < secondEnd && secondStart < firstEnd) {
          conflicts.add(first.id);
          conflicts.add(second.id);
        }
      }
    }

    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final rows = <Widget Function()>[];
    if (scheduledTasks.isEmpty && dueHabits.isEmpty) {
      rows.add(
        () => _CalendarInlineEmpty(
          message: 'Nothing scheduled for ${selected.format()}.',
        ),
      );
    }
    if (scheduledTasks.isNotEmpty) {
      for (final item in timed) {
        final conflict = conflicts.contains(item.commitment.id);
        rows.add(() => _ScheduledTaskTile(item: item, conflict: conflict));
      }
      for (final item in scheduledTasks.where(
        (item) => item.commitment.plannedStartMinutes == null,
      )) {
        rows.add(() => _ScheduledTaskTile(item: item, conflict: false));
      }
    }
    if (dueHabits.isNotEmpty) {
      rows.add(
        () => const LockinSectionHeading(title: 'Habits', eyebrow: 'Scheduled'),
      );
      for (final habit in dueHabits) {
        rows.add(() => _HabitAgendaTile(habit: habit, date: selected));
      }
    }
    if (overdueTasks.isNotEmpty) {
      rows.add(
        () => const LockinSectionHeading(
          title: 'Overdue',
          eyebrow: 'Needs attention',
        ),
      );
      for (final item in overdueTasks.take(5)) {
        rows.add(
          () => _ScheduledTaskTile(item: item, conflict: false, overdue: true),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: LockinSpacing.space3),
        Semantics(
          header: true,
          child: Text(
            'Daily agenda',
            style: typography.titleL.copyWith(color: colors.ink),
          ),
        ),
        const SizedBox(height: LockinSpacing.space1),
        Text(
          selected.format(),
          style: typography.bodyS.copyWith(color: colors.inkSecondary),
        ),
        const SizedBox(height: LockinSpacing.space3),
        ListView.builder(
          key: const ValueKey<String>('calendar-day-agenda'),
          primary: false,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: rows.length,
          itemBuilder: (context, index) => rows[index](),
        ),
      ],
    );
  }
}

class _ScheduledTaskTile extends ConsumerWidget {
  const _ScheduledTaskTile({
    required this.item,
    required this.conflict,
    this.overdue = false,
  });

  final TaskItem item;
  final bool conflict;
  final bool overdue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final commitment = item.commitment;
    final completed = item.isCompleted;
    final start = commitment.plannedStartMinutes;
    final duration = commitment.plannedDurationMinutes;
    final timeText = start == null
        ? 'Any time'
        : '${_formatMinutes(start)}${duration == null ? '' : ' · $duration min'}';
    final subtitle =
        '${overdue ? 'Overdue · ' : ''}$timeText'
        '${conflict ? ' · Schedule conflict' : ''}';

    void openTask() {
      lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
      context.push(RoutePaths.taskEditPath(commitment.id));
    }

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
                    semanticLabel: completed
                        ? 'Mark ${commitment.title} open'
                        : 'Complete ${commitment.title}',
                    onChanged: (value) async {
                      final next = value ?? false;
                      lockinHaptic(enabled: haptics, success: next);
                      await ref
                          .read(taskRepositoryProvider)
                          .setCompleted(commitment.id, next);
                    },
                  ),
                ),
                const SizedBox(width: LockinSpacing.space1),
                Expanded(
                  child: InkWell(
                    onTap: openTask,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: LockinSpacing.space2,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  commitment.title,
                                  style: typography.bodyL.copyWith(
                                    color: colors.ink,
                                  ),
                                ),
                                const SizedBox(height: LockinSpacing.space1),
                                Text(
                                  subtitle,
                                  style: typography.bodyS.copyWith(
                                    color: conflict
                                        ? colors.danger
                                        : colors.inkSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: LockinSpacing.space2),
                          ExcludeSemantics(
                            child: Icon(
                              Icons.chevron_right,
                              size: LockinDimensions.iconControl,
                              color: colors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const _AgendaDivider(),
      ],
    );
  }
}

class _HabitAgendaTile extends ConsumerWidget {
  const _HabitAgendaTile({required this.habit, required this.date});

  final HabitItem habit;
  final CalendarDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final count = habit.countOn(date);
    final target = habit.commitment.targetCount;
    final complete = count >= target;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LockinDimensions.habitRowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: LockinDimensions.touchTarget,
                  child: Checkbox(
                    value: complete,
                    semanticLabel: complete
                        ? 'Mark ${habit.commitment.title} incomplete'
                        : 'Complete ${habit.commitment.title}',
                    onChanged: (value) async {
                      lockinHaptic(enabled: haptics, success: value == true);
                      await ref
                          .read(habitStreakControllerProvider)
                          .setCount(
                            habit.commitment.id,
                            date,
                            value == true ? target : 0,
                          );
                    },
                  ),
                ),
                const SizedBox(width: LockinSpacing.space1),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.commitment.title,
                        style: typography.bodyL.copyWith(color: colors.ink),
                      ),
                      const SizedBox(height: LockinSpacing.space1),
                      Text(
                        complete ? 'Completed' : '$count / $target repetitions',
                        style: typography.bodyS.copyWith(
                          color: colors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: LockinSpacing.space2),
                ExcludeSemantics(
                  child: Icon(
                    Icons.loop,
                    size: LockinDimensions.iconControl,
                    color: colors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const _AgendaDivider(),
      ],
    );
  }
}

class _CalendarInlineEmpty extends StatelessWidget {
  const _CalendarInlineEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.event_note_outlined,
              size: LockinDimensions.iconControl,
              color: colors.inkSecondary,
            ),
          ),
          const SizedBox(width: LockinSpacing.space2),
          Expanded(
            child: Text(
              message,
              style: typography.bodyM.copyWith(color: colors.inkSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgendaDivider extends StatelessWidget {
  const _AgendaDivider();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return Padding(
      padding: const EdgeInsets.only(left: _agendaDividerInset),
      child: SizedBox(
        height: LockinSpacing.hairline,
        child: ColoredBox(color: colors.border),
      ),
    );
  }
}

class _CalendarHairline extends StatelessWidget {
  const _CalendarHairline();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return SizedBox(
      height: LockinSpacing.hairline,
      child: ColoredBox(color: colors.border),
    );
  }
}

class _CalendarSkeleton extends StatelessWidget {
  const _CalendarSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading calendar',
      child: ExcludeSemantics(
        child: Column(
          key: const ValueKey<String>('calendar-skeleton'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                LockinSkeleton(
                  height: LockinDimensions.touchTarget,
                  width: LockinDimensions.touchTarget,
                ),
                SizedBox(width: LockinSpacing.space2),
                Expanded(child: LockinSkeleton(height: 20)),
                SizedBox(width: LockinSpacing.space2),
                LockinSkeleton(
                  height: LockinDimensions.touchTarget,
                  width: LockinDimensions.touchTarget,
                ),
              ],
            ),
            const SizedBox(height: LockinSpacing.space3),
            const LockinSkeleton(height: LockinDimensions.segmentedHeight),
            const SizedBox(height: LockinSpacing.space3),
            Row(
              children: [
                for (var index = 0; index < 7; index++)
                  const Expanded(
                    child: Center(child: LockinSkeleton(height: 12, width: 16)),
                  ),
              ],
            ),
            const SizedBox(height: LockinSpacing.space2),
            for (var week = 0; week < 6; week++) ...[
              Row(
                children: [
                  for (var weekday = 0; weekday < 7; weekday++) ...[
                    if (weekday > 0)
                      const SizedBox(width: LockinSpacing.space1),
                    const Expanded(
                      child: LockinSkeleton(
                        height: LockinDimensions.calendarCellMinHeight,
                      ),
                    ),
                  ],
                ],
              ),
              if (week < 5) const SizedBox(height: LockinSpacing.space1),
            ],
          ],
        ),
      ),
    );
  }
}

String _monthName(int month) => const [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][month - 1];

String _weekdayName(int weekday) => const [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
][weekday - 1];

String _formatMinutes(int minutes) {
  final hour = minutes ~/ 60;
  final minute = minutes % 60;
  final suffix = hour >= 12 ? 'PM' : 'AM';
  final displayHour = hour == 0
      ? 12
      : hour > 12
      ? hour - 12
      : hour;
  return '$displayHour:${minute.toString().padLeft(2, '0')} $suffix';
}
