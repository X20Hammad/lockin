// Task list model composed from shared commitment, category, and completion entities.

import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/category.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/completion.dart';
import '../../../core/domain/enums.dart';

/// Task view model that joins its shared commitment and optional related rows.
final class TaskItem {
  /// Creates a task item.
  const TaskItem({required this.commitment, this.category, this.completion});

  /// Task commitment.
  final Commitment commitment;

  /// Optional category.
  final Category? category;

  /// Optional successful completion.
  final Completion? completion;

  /// Whether a done completion exists.
  bool get isCompleted => completion?.status == CompletionStatus.done;

  /// Completion instant, when completed.
  DateTime? get completedAt =>
      isCompleted ? completion?.completedAt.toUtc() : null;

  /// Whether this open task has a due date before today.
  bool isOverdue(CalendarDate today) =>
      !isCompleted && commitment.dueDate != null && commitment.dueDate! < today;

  /// Whether the task is due today.
  bool isDueToday(CalendarDate today) => commitment.dueDate == today;
}
