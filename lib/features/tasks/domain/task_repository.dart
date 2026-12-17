// Task-specific repository contract over shared commitment data.

import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/enums.dart';
import 'task_item.dart';
import 'task_query.dart';

/// Reads and changes one-off task commitments.
abstract interface class TaskRepository {
  /// Watches tasks joined with categories and their done completion.
  Stream<List<TaskItem>> watchTasks(TaskQuery query);

  /// Watches open tasks due on or before [date].
  Stream<List<TaskItem>> watchOpenTasksDueOnOrBefore(CalendarDate date);

  /// Gets a task by ID.
  Future<TaskItem?> getById(String id);

  /// Creates a new one-off task.
  Future<Commitment> create({
    required String title,
    String? notes,
    CalendarDate? dueDate,
    Priority priority = Priority.none,
    String? categoryId,
    int? plannedStartMinutes,
    int? plannedDurationMinutes,
  });

  /// Updates an existing task commitment.
  Future<Commitment> update(Commitment updated);

  /// Marks a task complete or open.
  Future<void> setCompleted(String taskId, bool completed);

  /// Archives a task while preserving its completion history.
  Future<void> archive(String taskId);

  /// Deletes a task.
  Future<void> delete(String taskId);
}
