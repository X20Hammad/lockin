// Task form actions, validation, loading, and repository error translation.
// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/exceptions.dart';
import '../domain/task_item.dart';
import 'tasks_providers.dart';
import '../../gamification/data/gamification_service.dart';

/// Task form state and persistence actions.
final taskFormControllerProvider =
    AsyncNotifierProvider<TaskFormController, TaskItem?>(
      TaskFormController.new,
    );

/// Owns loading, validation, save, completion, and deletion for task forms.
class TaskFormController extends AsyncNotifier<TaskItem?> {
  @override
  Future<TaskItem?> build() async => null;

  /// Loads an active task for editing.
  Future<void> load(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final item = await ref.read(taskRepositoryProvider).getById(id);
      if (item == null)
        throw const NotFoundException('This task could not be found.');
      return item;
    });
  }

  /// Validates and saves a new or existing task.
  Future<String> save({
    String? id,
    required String title,
    String? notes,
    CalendarDate? dueDate,
    required Priority priority,
    String? categoryId,
    int? plannedStartMinutes,
    int? plannedDurationMinutes,
  }) async {
    final clean = title.trim();
    if (clean.isEmpty || clean.length > 120)
      throw const ValidationException(
        'Enter a task title from 1 to 120 characters.',
      );
    state = const AsyncLoading();
    String? savedId;
    state = await AsyncValue.guard(() async {
      final repository = ref.read(taskRepositoryProvider);
      if (id == null) {
        final created = await repository.create(
          title: clean,
          notes: notes,
          dueDate: dueDate,
          priority: priority,
          categoryId: categoryId,
          plannedStartMinutes: plannedStartMinutes,
          plannedDurationMinutes: plannedDurationMinutes,
        );
        savedId = created.id;
        return repository.getById(created.id);
      }
      final current = await repository.getById(id);
      if (current == null)
        throw const NotFoundException('This task could not be found.');
      final updated = current.commitment.copyWith(
        title: clean,
        notes: notes,
        clearNotes: notes == null || notes.trim().isEmpty,
        dueDate: dueDate,
        clearDueDate: dueDate == null,
        priority: priority,
        categoryId: categoryId,
        clearCategoryId: categoryId == null,
        plannedStartMinutes: plannedStartMinutes,
        clearPlannedStart: plannedStartMinutes == null,
        plannedDurationMinutes: plannedDurationMinutes,
        clearPlannedDuration: plannedDurationMinutes == null,
      );
      await repository.update(updated);
      savedId = id;
      return repository.getById(id);
    });
    state.whenOrNull(error: (error, _) => throw _friendly(error));
    return savedId!;
  }

  /// Changes the completion state for [id].
  Future<void> setCompleted(String id, bool completed) async => ref
      .read(taskRepositoryProvider)
      .setCompleted(id, completed)
      .then((_) => ref.invalidate(gamificationSnapshotProvider));

  /// Deletes the specified task.
  Future<void> delete(String id) async =>
      ref.read(taskRepositoryProvider).delete(id);
  Exception _friendly(Object error) =>
      error is ValidationException || error is NotFoundException
      ? error as Exception
      : const ValidationException(
          'Could not save this task. Please try again.',
        );
}
