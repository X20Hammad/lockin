// Drift-backed task repository joining commitments, categories, and completions.
// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/data/mappers/category_mapper.dart';
import '../../../core/data/mappers/commitment_mapper.dart';
import '../../../core/data/mappers/completion_mapper.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/clock.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/domain/recurrence.dart';
import '../../../core/utils/notification_log.dart';
import '../../../core/data/repositories/drift_completion_repository.dart';
import '../../reminders/domain/reminder_repository.dart';
import '../../gamification/data/gamification_service.dart';
import '../domain/task_item.dart';
import '../domain/task_query.dart';
import '../domain/task_repository.dart';

/// SQLite implementation of [TaskRepository].
final class DriftTaskRepository implements TaskRepository {
  /// Creates a repository over [database] and [clock].
  DriftTaskRepository(
    this.database,
    this.clock, {
    this.reminders,
    this.gamification,
  });

  /// Database used for task reads and writes.
  final AppDatabase database;

  /// Clock used for task dates and timestamps.
  final Clock clock;

  /// Reminder scheduler used to cancel and refresh task notifications.
  final ReminderRepository? reminders;
  final GamificationService? gamification;
  static const _uuid = Uuid();

  Stream<List<TaskItem>> _watch({
    TaskQuery? query,
    CalendarDate? dueOnOrBefore,
  }) {
    final joined =
        database.select(database.commitments).join([
          leftOuterJoin(
            database.categories,
            database.categories.id.equalsExp(database.commitments.categoryId),
          ),
          leftOuterJoin(
            database.completions,
            database.completions.commitmentId.equalsExp(
                  database.commitments.id,
                ) &
                database.completions.status.equals(CompletionStatus.done.name),
          ),
        ])..where(
          database.commitments.type.equals(CommitmentType.task.name) &
              database.commitments.status.equals(CommitmentStatus.active.name),
        );
    if (query?.categoryId != null)
      joined.where(database.commitments.categoryId.equals(query!.categoryId!));
    if (dueOnOrBefore != null)
      joined.where(
        database.commitments.dueDate.isNotNull() &
            database.commitments.dueDate.isSmallerOrEqualValue(
              dueOnOrBefore.format(),
            ),
      );
    return joined.watch().map((rows) {
      var items = rows
          .map(
            (row) => TaskItem(
              commitment: CommitmentMapper.fromRow(
                row.readTable(database.commitments),
              ),
              category: row.readTableOrNull(database.categories) == null
                  ? null
                  : CategoryMapper.fromRow(row.readTable(database.categories)),
              completion: row.readTableOrNull(database.completions) == null
                  ? null
                  : CompletionMapper.fromRow(
                      row.readTable(database.completions),
                    ),
            ),
          )
          .toList();
      if (dueOnOrBefore != null)
        items = items.where((item) => !item.isCompleted).toList();
      final filter = query?.completionFilter ?? TaskCompletionFilter.all;
      if (filter == TaskCompletionFilter.open)
        items = items.where((item) => !item.isCompleted).toList();
      if (filter == TaskCompletionFilter.completed)
        items = items.where((item) => item.isCompleted).toList();
      items.sort(
        (a, b) => _compare(a, b, query?.sort ?? TaskSort.dueDate, filter),
      );
      return items;
    });
  }

  int _priority(Commitment item) => switch (item.priority) {
    Priority.high => 3,
    Priority.medium => 2,
    Priority.low => 1,
    Priority.none => 0,
  };
  int _due(Commitment a, Commitment b) {
    if (a.dueDate == null && b.dueDate != null) return 1;
    if (a.dueDate != null && b.dueDate == null) return -1;
    return a.dueDate?.compareTo(b.dueDate!) ?? 0;
  }

  int _compare(
    TaskItem a,
    TaskItem b,
    TaskSort sort,
    TaskCompletionFilter filter,
  ) {
    if (filter == TaskCompletionFilter.completed)
      return (b.completedAt ?? DateTime(0)).compareTo(
        a.completedAt ?? DateTime(0),
      );
    final priority = _priority(b.commitment).compareTo(_priority(a.commitment));
    final due = _due(a.commitment, b.commitment);
    final created = a.commitment.createdAt.compareTo(b.commitment.createdAt);
    return switch (sort) {
      TaskSort.dueDate =>
        due != 0
            ? due
            : priority != 0
            ? priority
            : created,
      TaskSort.priority =>
        priority != 0
            ? priority
            : due != 0
            ? due
            : created,
      TaskSort.newest => b.commitment.createdAt.compareTo(
        a.commitment.createdAt,
      ),
    };
  }

  @override
  Stream<List<TaskItem>> watchTasks(TaskQuery query) => _watch(query: query);
  @override
  Stream<List<TaskItem>> watchOpenTasksDueOnOrBefore(CalendarDate date) =>
      _watch(dueOnOrBefore: date);
  @override
  Future<TaskItem?> getById(String id) async {
    final row =
        await (database.select(database.commitments)..where(
              (item) =>
                  item.id.equals(id) &
                  item.type.equals(CommitmentType.task.name) &
                  item.status.equals(CommitmentStatus.active.name),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    final category = row.categoryId == null
        ? null
        : await (database.select(database.categories)
                ..where((item) => item.id.equals(row.categoryId!)))
              .getSingleOrNull();
    final completion =
        await (database.select(database.completions)..where(
              (item) =>
                  item.commitmentId.equals(id) &
                  item.status.equals(CompletionStatus.done.name),
            ))
            .getSingleOrNull();
    return TaskItem(
      commitment: CommitmentMapper.fromRow(row),
      category: category == null ? null : CategoryMapper.fromRow(category),
      completion: completion == null
          ? null
          : CompletionMapper.fromRow(completion),
    );
  }

  @override
  Future<Commitment> create({
    required String title,
    String? notes,
    CalendarDate? dueDate,
    Priority priority = Priority.none,
    String? categoryId,
    int? plannedStartMinutes,
    int? plannedDurationMinutes,
  }) async {
    final cleanedTitle = title.trim();
    if (cleanedTitle.isEmpty || cleanedTitle.length > 120)
      throw const ValidationException(
        'Title must contain 1 to 120 characters.',
      );
    final cleanedNotes = notes?.trim();
    final now = clock.now().toUtc();
    final commitment = Commitment(
      id: _uuid.v4(),
      type: CommitmentType.task,
      title: cleanedTitle,
      notes: cleanedNotes == null || cleanedNotes.isEmpty ? null : cleanedNotes,
      categoryId: categoryId,
      priority: priority,
      dueDate: dueDate,
      plannedStartMinutes: plannedStartMinutes,
      plannedDurationMinutes: plannedDurationMinutes,
      startDate: CalendarDate.today(clock),
      recurrence: Recurrence.none(),
      createdAt: now,
      updatedAt: now,
    );
    try {
      await database
          .into(database.commitments)
          .insert(CommitmentMapper.toCompanion(commitment));
    } on Exception {
      throw const ValidationException(
        'Could not save this task. Check its category and try again.',
      );
    }
    return commitment;
  }

  @override
  Future<Commitment> update(Commitment updated) async {
    if (updated.type != CommitmentType.task ||
        updated.recurrence.type != RecurrenceType.none)
      throw const ValidationException('Tasks must be one-off commitments.');
    final previous =
        await (database.select(database.commitments)..where(
              (row) =>
                  row.id.equals(updated.id) &
                  row.type.equals(CommitmentType.task.name),
            ))
            .getSingleOrNull();
    final title = updated.title.trim();
    if (title.isEmpty || title.length > 120)
      throw const ValidationException(
        'Title must contain 1 to 120 characters.',
      );
    final cleanedNotes = updated.notes?.trim();
    final value = updated.copyWith(
      title: title,
      notes: cleanedNotes,
      clearNotes: cleanedNotes == null || cleanedNotes.isEmpty,
      updatedAt: clock.now().toUtc(),
    );
    final count =
        await (database.update(database.commitments)..where(
              (row) =>
                  row.id.equals(value.id) &
                  row.type.equals(CommitmentType.task.name),
            ))
            .write(CommitmentMapper.toCompanion(value));
    if (count == 0) throw const NotFoundException('Task not found.');
    try {
      if (value.status != CommitmentStatus.active ||
          (previous != null && previous.dueDate != value.dueDate?.format())) {
        await reminders?.disable(value.id);
      } else {
        await reminders?.refreshForCommitment(value.id);
      }
    } catch (error) {
      // A task update must remain saved if OS scheduling fails.
      NotificationLog.error(
        'Reminder update for task ${value.id} failed: $error',
      );
    }
    return value;
  }

  @override
  Future<void> setCompleted(String taskId, bool completed) async {
    await database.transaction(() async {
      final task =
          await (database.select(database.commitments)..where(
                (row) =>
                    row.id.equals(taskId) &
                    row.type.equals(CommitmentType.task.name),
              ))
              .getSingleOrNull();
      if (task == null) throw const NotFoundException('Task not found.');
      final completionRepository = DriftCompletionRepository(database, clock);
      await completionRepository.clearForCommitment(taskId);
      if (completed)
        await completionRepository.record(
          commitmentId: taskId,
          date: CalendarDate.today(clock),
        );
    });
    if (completed) {
      await gamification?.awardTask(taskId);
    } else {
      await gamification?.removeTaskReward(taskId);
    }
    try {
      // Keep the saved reminder enabled; refresh suppresses completed tasks and
      // will schedule it again if the task is reopened.
      await reminders?.refreshForCommitment(taskId);
    } catch (error) {
      // Keep completion available when OS scheduling is unavailable.
      NotificationLog.error('Reminder refresh after completion failed: $error');
    }
  }

  @override
  Future<void> archive(String taskId) async {
    await database.transaction(() async {
      final changed =
          await (database.update(database.commitments)..where(
                (row) =>
                    row.id.equals(taskId) &
                    row.type.equals(CommitmentType.task.name),
              ))
              .write(
                CommitmentsCompanion(
                  status: const Value(CommitmentStatus.archived),
                  updatedAt: Value(clock.now().toUtc()),
                ),
              );
      if (changed == 0) throw const NotFoundException('Task not found.');
      await (database.delete(
        database.dailyTopThree,
      )..where((row) => row.commitmentId.equals(taskId))).go();
    });
    try {
      await reminders?.disable(taskId);
    } catch (error) {
      // Archived tasks are excluded when reminder schedules are restored.
      NotificationLog.error(
        'Disabling reminder for archived task failed: $error',
      );
    }
  }

  @override
  Future<void> delete(String taskId) async {
    try {
      await reminders?.remove(taskId);
    } catch (error) {
      // The database cascade still removes reminder settings.
      NotificationLog.error(
        'Removing reminder for deleted task failed: $error',
      );
    }
    final count =
        await (database.delete(database.commitments)..where(
              (row) =>
                  row.id.equals(taskId) &
                  row.type.equals(CommitmentType.task.name),
            ))
            .go();
    if (count == 0) throw const NotFoundException('Task not found.');
  }
}
