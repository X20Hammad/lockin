// Smart monthly, weekly, and daily task and habit calendar.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../habits/application/habit_streak_controller.dart';
import '../../habits/application/habits_providers.dart';
import '../../tasks/application/tasks_providers.dart';
import '../../today/application/today_providers.dart';
import '../application/calendar_providers.dart';

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(calendarSelectedDateProvider);
    final view = ref.watch(calendarViewProvider);
    final today = ref.watch(todayProvider);
    final tasks = ref.watch(calendarTasksProvider);
    final habits = ref.watch(calendarHabitsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Planning'), Text('Calendar')],
        ),
        actions: [
          IconButton(
            tooltip: 'Return to today',
            onPressed: () =>
                ref.read(calendarSelectedDateProvider.notifier).select(today),
            icon: const Icon(Icons.today_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('${RoutePaths.taskNewPath}?due=${selected.format()}');
        },
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),
      body: tasks.isLoading || habits.isLoading
          ? const Center(child: CircularProgressIndicator())
          : tasks.hasError || habits.hasError
          ? Center(
              child: TextButton.icon(
                onPressed: () {
                  ref.invalidate(allActiveTaskItemsProvider);
                  ref.invalidate(activeHabitsProvider);
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Calendar could not load'),
              ),
            )
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 100),
                children: [
                  _CalendarHeader(selected: selected, view: view, today: today),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacing16,
                    ),
                    child: SegmentedButton<CalendarView>(
                      segments: const [
                        ButtonSegment(
                          value: CalendarView.month,
                          label: Text('Month'),
                        ),
                        ButtonSegment(
                          value: CalendarView.week,
                          label: Text('Week'),
                        ),
                        ButtonSegment(
                          value: CalendarView.day,
                          label: Text('Day'),
                        ),
                      ],
                      selected: {view},
                      onSelectionChanged: (values) => ref
                          .read(calendarViewProvider.notifier)
                          .select(values.first),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacing12),
                  switch (view) {
                    CalendarView.month => _MonthView(
                      selected: selected,
                      today: today,
                      tasks: tasks.value ?? const [],
                      habits: habits.value ?? const [],
                    ),
                    CalendarView.week => _WeekView(
                      selected: selected,
                      today: today,
                      tasks: tasks.value ?? const [],
                      habits: habits.value ?? const [],
                    ),
                    CalendarView.day => _DayAgenda(
                      selected: selected,
                      today: today,
                      tasks: tasks.value ?? const [],
                      habits: habits.value ?? const [],
                    ),
                  },
                ],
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
    final title = view == CalendarView.month
        ? '${_monthName(selected.month)} ${selected.year}'
        : selected.format();
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacing16),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous',
            onPressed: () =>
                ref.read(calendarSelectedDateProvider.notifier).previousMonth(),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          IconButton(
            tooltip: 'Next',
            onPressed: () =>
                ref.read(calendarSelectedDateProvider.notifier).nextMonth(),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _MonthView extends ConsumerWidget {
  const _MonthView({
    required this.selected,
    required this.today,
    required this.tasks,
    required this.habits,
  });

  final CalendarDate selected;
  final CalendarDate today;
  final List<dynamic> tasks;
  final List<dynamic> habits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = CalendarDate(selected.year, selected.month, 1);
    final gridStart = first.addDays(1 - first.weekday);
    final monthName = _monthName(selected.month);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spacing16,
        0,
        AppConstants.spacing16,
        AppConstants.spacing16,
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final label in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
            ],
          ),
          for (var week = 0; week < 6; week++)
            Row(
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
        ],
      ),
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
  final List<dynamic> tasks;
  final List<dynamic> habits;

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
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.radius12),
        onTap: () {
          ref.read(calendarSelectedDateProvider.notifier).select(date);
          ref.read(calendarViewProvider.notifier).select(CalendarView.day);
        },
        child: AnimatedContainer(
          duration: AppConstants.durationShort,
          height: 68,
          decoration: BoxDecoration(
            color: isSelected
                ? scheme.primaryContainer.withValues(alpha: 0.55)
                : scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppConstants.radius12),
            border: Border.all(
              color: isToday ? scheme.secondary : scheme.outlineVariant,
              width: isToday ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${date.day}',
                style: TextStyle(
                  color: date.month == month
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant.withValues(alpha: 0.45),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (taskCount > 0)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  if (habitCount > 0)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: scheme.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekView extends ConsumerWidget {
  const _WeekView({
    required this.selected,
    required this.today,
    required this.tasks,
    required this.habits,
  });

  final CalendarDate selected;
  final CalendarDate today;
  final List<dynamic> tasks;
  final List<dynamic> habits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final start = selected.addDays(1 - selected.weekday);
    return Column(
      children: [
        for (var index = 0; index < 7; index++)
          _WeekDay(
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
    required this.date,
    required this.selected,
    required this.today,
    required this.tasks,
    required this.habits,
  });

  final CalendarDate date;
  final CalendarDate selected;
  final CalendarDate today;
  final List<dynamic> tasks;
  final List<dynamic> habits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskCount = tasks
        .where((item) => item.commitment.dueDate == date)
        .length;
    final habitCount = habits
        .where((item) => habitDueOnDate(item, date))
        .length;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacing16,
        vertical: AppConstants.spacing4,
      ),
      child: InkWell(
        onTap: () {
          ref.read(calendarSelectedDateProvider.notifier).select(date);
          ref.read(calendarViewProvider.notifier).select(CalendarView.day);
        },
        child: Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: date == today
                  ? scheme.secondary
                  : scheme.surfaceContainerHigh,
              child: Text(
                '${date.day}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            title: Text(_weekdayName(date.weekday)),
            subtitle: Text('$taskCount tasks · $habitCount habits'),
            trailing: const Icon(Icons.chevron_right),
          ),
        ),
      ),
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
  final List<dynamic> tasks;
  final List<dynamic> habits;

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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LockinSectionHeading(
            title: 'Daily agenda',
            eyebrow: selected.format(),
          ),
          if (scheduledTasks.isEmpty && dueHabits.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spacing16),
                child: Text(
                  'Nothing scheduled for ${selected.format()}.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          if (scheduledTasks.isNotEmpty)
            for (final item in timed)
              _ScheduledTaskTile(
                item: item,
                conflict: conflicts.contains(item.commitment.id),
                selectedDate: selected,
              ),
          for (final item in scheduledTasks.where(
            (item) => item.commitment.plannedStartMinutes == null,
          ))
            _ScheduledTaskTile(
              item: item,
              conflict: false,
              selectedDate: selected,
            ),
          if (dueHabits.isNotEmpty) ...[
            const LockinSectionHeading(title: 'Habits', eyebrow: 'Scheduled'),
            for (final habit in dueHabits)
              _HabitAgendaTile(habit: habit, date: selected),
          ],
          if (overdueTasks.isNotEmpty) ...[
            const LockinSectionHeading(
              title: 'Overdue',
              eyebrow: 'Needs attention',
            ),
            for (final item in overdueTasks.take(5))
              _ScheduledTaskTile(
                item: item,
                conflict: false,
                selectedDate: selected,
                overdue: true,
              ),
          ],
        ],
      ),
    );
  }
}

class _ScheduledTaskTile extends ConsumerWidget {
  const _ScheduledTaskTile({
    required this.item,
    required this.conflict,
    required this.selectedDate,
    this.overdue = false,
  });

  final dynamic item;
  final bool conflict;
  final CalendarDate selectedDate;
  final bool overdue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commitment = item.commitment;
    final completed = item.isCompleted;
    final start = commitment.plannedStartMinutes as int?;
    final duration = commitment.plannedDurationMinutes as int?;
    final timeText = start == null
        ? 'Any time'
        : '${_formatMinutes(start)}${duration == null ? '' : ' · ${duration} min'}';
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: completed,
          onChanged: (value) async {
            await ref
                .read(taskRepositoryProvider)
                .setCompleted(commitment.id, value ?? false);
          },
        ),
        title: Text(commitment.title),
        subtitle: Text(
          '${overdue ? 'Overdue · ' : ''}$timeText'
          '${conflict ? ' · Schedule conflict' : ''}',
          style: conflict
              ? TextStyle(color: Theme.of(context).colorScheme.error)
              : null,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(RoutePaths.taskEditPath(commitment.id)),
      ),
    );
  }
}

class _HabitAgendaTile extends ConsumerWidget {
  const _HabitAgendaTile({required this.habit, required this.date});

  final dynamic habit;
  final CalendarDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = habit.countOn(date);
    final target = habit.commitment.targetCount;
    final complete = count >= target;
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: complete,
          onChanged: (value) async {
            await ref
                .read(habitStreakControllerProvider)
                .setCount(
                  habit.commitment.id,
                  date,
                  value == true ? target : 0,
                );
          },
        ),
        title: Text(habit.commitment.title),
        subtitle: Text(complete ? 'Completed' : '$count / $target repetitions'),
        trailing: const Icon(Icons.loop),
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
