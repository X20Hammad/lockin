// Riverpod providers for task filtering, repositories, and task streams.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/providers/today_provider.dart';
import '../../reminders/application/reminder_providers.dart';
import '../../gamification/data/gamification_service.dart';
import '../data/drift_task_repository.dart';
import '../domain/task_item.dart';
import '../domain/task_query.dart';
import '../domain/task_repository.dart';

/// Task repository backed by the shared local database.
final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => DriftTaskRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
    reminders: ref.watch(reminderRepositoryProvider),
    gamification: ref.watch(gamificationServiceProvider),
  ),
);

/// Persistent-in-memory filter/sort selection for the Tasks tab.
final taskQueryProvider = NotifierProvider<TaskQueryNotifier, TaskQuery>(
  TaskQueryNotifier.new,
);

/// Owns the current task list query.
class TaskQueryNotifier extends Notifier<TaskQuery> {
  @override
  TaskQuery build() => const TaskQuery();

  /// Updates the completion filter.
  void setCompletion(TaskCompletionFilter value) =>
      state = state.copyWith(completionFilter: value);

  /// Updates the optional category filter.
  void setCategory(String? value) =>
      state = state.copyWith(categoryId: value, clearCategory: value == null);

  /// Updates task sorting.
  void setSort(TaskSort value) => state = state.copyWith(sort: value);

  /// Resets filters while keeping selected sort.
  void clearFilters() => state = state.copyWith(
    completionFilter: TaskCompletionFilter.open,
    clearCategory: true,
  );
}

/// Reactive list of tasks matching the current query.
final tasksProvider = StreamProvider<List<TaskItem>>(
  (ref) => ref
      .watch(taskRepositoryProvider)
      .watchTasks(ref.watch(taskQueryProvider)),
);

/// Provides typed today access to keep query consumers independent of UI.
final taskTodayProvider = Provider((ref) => ref.watch(todayProvider));
