// Immutable task filter and sort key.

/// Completion filter for task lists.
enum TaskCompletionFilter { open, completed, all }

/// Sort strategy for task lists.
enum TaskSort { dueDate, priority, newest }

/// Value object describing a task list query.
final class TaskQuery {
  /// Creates a task query.
  const TaskQuery({
    this.completionFilter = TaskCompletionFilter.open,
    this.categoryId,
    this.sort = TaskSort.dueDate,
  });

  /// Completion state filter.
  final TaskCompletionFilter completionFilter;

  /// Optional category UUID.
  final String? categoryId;

  /// Sort order.
  final TaskSort sort;

  /// Copies this query with selected fields changed.
  TaskQuery copyWith({
    TaskCompletionFilter? completionFilter,
    String? categoryId,
    bool clearCategory = false,
    TaskSort? sort,
  }) => TaskQuery(
    completionFilter: completionFilter ?? this.completionFilter,
    categoryId: clearCategory ? null : categoryId ?? this.categoryId,
    sort: sort ?? this.sort,
  );
  @override
  bool operator ==(Object other) =>
      other is TaskQuery &&
      completionFilter == other.completionFilter &&
      categoryId == other.categoryId &&
      sort == other.sort;
  @override
  int get hashCode => Object.hash(completionFilter, categoryId, sort);
}
