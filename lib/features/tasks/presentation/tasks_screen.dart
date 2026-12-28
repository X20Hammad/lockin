// Quiet Ledger task list with a single filter lane, grouped due dates, and task actions.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/category.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../../categories/application/categories_providers.dart';
import '../application/tasks_providers.dart';
import '../domain/task_grouping.dart';
import '../domain/task_item.dart';
import '../domain/task_query.dart';
import 'widgets/task_section_header.dart';
import 'widgets/task_tile.dart';

/// Task list screen.
class TasksScreen extends ConsumerWidget {
  /// Creates the task list.
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(taskQueryProvider);
    final tasks = ref.watch(tasksProvider);
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final today = ref.watch(todayProvider);
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final grouped =
        query.completionFilter == TaskCompletionFilter.open &&
        query.sort == TaskSort.dueDate;

    return LockinPage(
      contentWidth: LockinPageContentWidth.reading,
      bottomClearance: LockinPageBottomClearance.navigation,
      appBarActions: [
        PopupMenuButton<TaskSort>(
          tooltip: 'Sort tasks',
          initialValue: query.sort,
          onSelected: (value) {
            if (value == query.sort) return;
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
            ref.read(taskQueryProvider.notifier).setSort(value);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: TaskSort.dueDate, child: Text('Due date')),
            PopupMenuItem(value: TaskSort.priority, child: Text('Priority')),
            PopupMenuItem(value: TaskSort.newest, child: Text('Newest')),
          ],
          icon: const Icon(Icons.sort),
        ),
        IconButton(
          tooltip: 'New task',
          onPressed: () {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
            context.push(RoutePaths.taskNewPath);
          },
          icon: const Icon(Icons.add),
        ),
      ],
      header: const LockinPageHeader(title: 'Tasks'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TaskFilterBar(
            query: query,
            categories: categories,
            onCompletion: (value) {
              if (query.completionFilter == value) return;
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
              ref.read(taskQueryProvider.notifier).setCompletion(value);
            },
            onCategory: (value) {
              if (query.categoryId == value) return;
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
              ref.read(taskQueryProvider.notifier).setCategory(value);
            },
          ),
          const SizedBox(height: LockinSpacing.space6),
          tasks.when(
            loading: () => const _TaskListSkeleton(),
            error: (error, _) => LockinEmptyState(
              icon: Icons.error_outline,
              title: "Tasks couldn't load.",
              message: error is NotFoundException
                  ? 'This task is no longer available.'
                  : 'Try again. Your data is stored on this device.',
              actionLabel: 'Retry',
              onAction: () {
                lockinHaptic(
                  enabled: haptics,
                  kind: LockinHapticKind.selection,
                );
                ref.invalidate(tasksProvider);
              },
              danger: true,
            ),
            data: (items) {
              if (items.isEmpty) {
                final hasFilters = query.categoryId != null;
                final completedView =
                    query.completionFilter == TaskCompletionFilter.completed;
                return LockinEmptyState(
                  icon: completedView
                      ? Icons.check_circle_outline
                      : Icons.task_alt,
                  title: completedView
                      ? 'No completed tasks yet'
                      : hasFilters
                      ? 'No tasks match these filters'
                      : 'No tasks yet',
                  message: completedView
                      ? 'Completed tasks will appear here.'
                      : null,
                  actionLabel: hasFilters
                      ? 'Clear filters'
                      : completedView
                      ? null
                      : 'New task',
                  onAction: hasFilters
                      ? () {
                          lockinHaptic(
                            enabled: haptics,
                            kind: LockinHapticKind.selection,
                          );
                          ref.read(taskQueryProvider.notifier).clearFilters();
                        }
                      : completedView
                      ? null
                      : () {
                          lockinHaptic(
                            enabled: haptics,
                            kind: LockinHapticKind.light,
                          );
                          context.push(RoutePaths.taskNewPath);
                        },
                );
              }
              if (!grouped) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in items)
                      _tile(context, ref, item, today, haptics),
                  ],
                );
              }
              final sections = groupTasks(items, today).nonEmpty;
              final rows = <Widget>[];
              var first = true;
              for (final section in sections.entries) {
                rows.add(TaskSectionHeader(section.key, first: first));
                first = false;
                for (final item in section.value) {
                  rows.add(_tile(context, ref, item, today, haptics));
                }
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    WidgetRef ref,
    TaskItem item,
    CalendarDate today,
    bool haptics,
  ) => AnimatedSwitcher(
    duration: lockinAnimationDuration(
      context,
      const Duration(milliseconds: 180),
    ),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeInCubic,
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.015, 0),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    ),
    child: TaskTile(
      key: ValueKey('${item.commitment.id}-${item.isCompleted}'),
      item: item,
      today: today,
      onToggle: (value) async {
        try {
          await ref
              .read(taskRepositoryProvider)
              .setCompleted(item.commitment.id, value);
        } on Exception {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not update this task.')),
            );
          }
        }
      },
      onOpen: () => context.push(RoutePaths.taskEditPath(item.commitment.id)),
      onFocus: () => context.push(RoutePaths.focusForTask(item.commitment.id)),
      onDelete: () => _confirmDelete(context, ref, item, haptics),
    ),
  );

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TaskItem item,
    bool haptics,
  ) async {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Delete ${item.commitment.title}?'),
        content: const Text(
          'This task and its completion history will be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.danger,
              foregroundColor: colors.onDanger,
            ),
            onPressed: () {
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
              Navigator.pop(dialog, true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) {
      try {
        await ref.read(taskRepositoryProvider).delete(item.commitment.id);
      } on Exception {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not delete this task.')),
          );
        }
      }
    }
  }
}

class _TaskFilterBar extends StatelessWidget {
  const _TaskFilterBar({
    required this.query,
    required this.categories,
    required this.onCompletion,
    required this.onCategory,
  });

  final TaskQuery query;
  final List<Category> categories;
  final ValueChanged<TaskCompletionFilter> onCompletion;
  final ValueChanged<String?> onCategory;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;

    Widget chip({
      Key? key,
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) => lockinChoiceChip(
      context: context,
      key: key,
      label: label,
      selected: selected,
      onTap: onTap,
    );

    final children = <Widget>[];
    void add(Widget child, {double gap = LockinSpacing.space2}) {
      if (children.isNotEmpty) children.add(SizedBox(width: gap));
      children.add(child);
    }

    for (final option in TaskCompletionFilter.values) {
      add(
        chip(
          key: ValueKey('task-filter-${option.name}'),
          label: switch (option) {
            TaskCompletionFilter.open => 'Open',
            TaskCompletionFilter.completed => 'Completed',
            TaskCompletionFilter.all => 'All',
          },
          selected: query.completionFilter == option,
          onTap: () => onCompletion(option),
        ),
      );
    }
    add(
      Container(width: 1, height: 24, color: colors.border),
      gap: LockinSpacing.space2,
    );
    final selectedCategory = categories
        .where((category) => category.id == query.categoryId)
        .firstOrNull;
    final categoryLabel = selectedCategory == null
        ? 'Category: All'
        : 'Category: ${selectedCategory.name}';

    add(
      PopupMenuButton<String>(
        key: const ValueKey('task-filter-category-button'),
        tooltip: 'Filter by category',
        initialValue: query.categoryId ?? '',
        onSelected: (value) => onCategory(value.isEmpty ? null : value),
        itemBuilder: (context) => [
          PopupMenuItem<String>(
            key: const ValueKey('task-filter-category-all'),
            value: '',
            child: Row(
              children: [
                if (query.categoryId == null)
                  const Icon(Icons.check, size: LockinDimensions.iconControl)
                else
                  const SizedBox(width: LockinDimensions.iconControl),
                const SizedBox(width: LockinSpacing.space2),
                const Text('All categories'),
              ],
            ),
          ),
          for (final category in categories)
            PopupMenuItem<String>(
              key: ValueKey('task-filter-category-${category.id}'),
              value: category.id,
              child: Row(
                children: [
                  if (query.categoryId == category.id)
                    const Icon(Icons.check, size: LockinDimensions.iconControl)
                  else
                    const SizedBox(width: LockinDimensions.iconControl),
                  const SizedBox(width: LockinSpacing.space2),
                  Flexible(child: Text(category.name)),
                ],
              ),
            ),
        ],
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LockinDimensions.touchTarget,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: LockinSpacing.space3,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.borderInteractive),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  categoryLabel,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: colors.ink),
                ),
                const SizedBox(width: LockinSpacing.space1),
                Icon(
                  Icons.arrow_drop_down,
                  size: LockinDimensions.iconControl,
                  color: colors.inkSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: children),
    );
  }
}

class _TaskListSkeleton extends StatelessWidget {
  const _TaskListSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < 5; index++) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: LockinDimensions.taskRowMinHeight,
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: LockinSpacing.space2),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: LockinDimensions.touchTarget,
                    child: Center(child: LockinSkeleton(height: 20, width: 20)),
                  ),
                  SizedBox(width: LockinSpacing.space1),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LockinSkeleton(height: 16, width: 180),
                        SizedBox(height: LockinSpacing.space2),
                        LockinSkeleton(height: 12, width: 110),
                      ],
                    ),
                  ),
                  SizedBox(width: LockinSpacing.space2),
                  LockinSkeleton(height: 20, width: 20),
                ],
              ),
            ),
          ),
          if (index < 4)
            Divider(
              height: LockinSpacing.hairline,
              thickness: LockinSpacing.hairline,
              color: colors.border,
              indent: LockinDimensions.touchTarget + LockinSpacing.space1,
            ),
        ],
      ],
    );
  }
}
