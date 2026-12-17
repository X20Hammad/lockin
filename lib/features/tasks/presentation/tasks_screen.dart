// Task list with persistent filters, grouped due dates, and task actions.
// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/category.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../categories/application/categories_providers.dart';
import '../application/tasks_providers.dart';
import '../domain/task_grouping.dart';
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
    final grouped =
        query.completionFilter == TaskCompletionFilter.open &&
        query.sort == TaskSort.dueDate;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Mission control'), Text('Tasks')],
        ),
        actions: [
          PopupMenuButton<TaskSort>(
            tooltip: 'Sort tasks',
            initialValue: query.sort,
            onSelected: ref.read(taskQueryProvider.notifier).setSort,
            itemBuilder: (_) => const [
              PopupMenuItem(value: TaskSort.dueDate, child: Text('Due date')),
              PopupMenuItem(value: TaskSort.priority, child: Text('Priority')),
              PopupMenuItem(value: TaskSort.newest, child: Text('Newest')),
            ],
            icon: const Icon(Icons.sort),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  for (final option in TaskCompletionFilter.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: ChoiceChip(
                        label: Text(switch (option) {
                          TaskCompletionFilter.open => 'Open',
                          TaskCompletionFilter.completed => 'Completed',
                          TaskCompletionFilter.all => 'All',
                        }),
                        selected: query.completionFilter == option,
                        onSelected: (_) => ref
                            .read(taskQueryProvider.notifier)
                            .setCompletion(option),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                ChoiceChip(
                  label: const Text('All categories'),
                  selected: query.categoryId == null,
                  onSelected: (_) =>
                      ref.read(taskQueryProvider.notifier).setCategory(null),
                ),
                for (final category in categories)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(category.name),
                      selected: query.categoryId == category.id,
                      onSelected: (_) => ref
                          .read(taskQueryProvider.notifier)
                          .setCategory(category.id),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: tasks.when(
              loading: () => ListView(
                children: [
                  Padding(
                    padding: EdgeInsets.all(AppConstants.spacing16),
                    child: LockinPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LockinSkeleton(height: 18, width: 180),
                          SizedBox(height: AppConstants.spacing12),
                          LockinSkeleton(height: 12),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              error: (error, _) => EmptyState(
                icon: Icons.error_outline,
                title: 'Tasks could not load',
                message: error is NotFoundException
                    ? 'This task is no longer available.'
                    : 'Check your connection to local storage and try again.',
                actionLabel: 'Retry',
                onAction: () => ref.invalidate(tasksProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  final hasFilters = query.categoryId != null;
                  final completedView =
                      query.completionFilter == TaskCompletionFilter.completed;
                  return EmptyState(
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
                        ? ref.read(taskQueryProvider.notifier).clearFilters
                        : completedView
                        ? null
                        : () => context.push(RoutePaths.taskNewPath),
                  );
                }
                if (!grouped)
                  return ListView.builder(
                    key: const PageStorageKey('tasks-flat'),
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _tile(context, ref, items[index], today),
                  );
                final sections = groupTasks(items, today).nonEmpty;
                final rows = <Widget>[];
                for (final section in sections.entries) {
                  rows.add(TaskSectionHeader(section.key));
                  for (final item in section.value) {
                    rows.add(_tile(context, ref, item, today));
                  }
                }
                return ListView(
                  key: const PageStorageKey('tasks-grouped'),
                  children: rows,
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.taskNewPath),
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    WidgetRef ref,
    item,
    today,
  ) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180),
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
      onDelete: () async {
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
                onPressed: () => Navigator.pop(dialog, true),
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
      },
    ),
  );
}
