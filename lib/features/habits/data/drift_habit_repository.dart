// Drift-backed habit repository using the shared commitment and completion tables.

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/data/mappers/category_mapper.dart';
import '../../../core/data/mappers/commitment_mapper.dart';
import '../../../core/data/mappers/completion_mapper.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/category.dart';
import '../../../core/domain/clock.dart';
import '../../../core/domain/commitment.dart';
import '../../../core/domain/completion.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/exceptions.dart';
import '../../../core/domain/recurrence.dart';
import '../../../core/domain/repositories/completion_repository.dart';
import '../../../core/utils/notification_log.dart';
import '../../reminders/domain/reminder_repository.dart';
import '../../gamification/data/gamification_service.dart';
import '../domain/habit_item.dart';
import '../domain/habit_query.dart';
import '../domain/habit_repository.dart';

/// SQLite implementation of [HabitRepository].
final class DriftHabitRepository implements HabitRepository {
  /// Creates a repository using the shared database, clock, and completion repository.
  DriftHabitRepository(
    this.database,
    this.clock,
    this.completionRepository, {
    this.reminders,
    this.gamification,
  });

  /// Shared application database.
  final AppDatabase database;

  /// Injected instant source.
  final Clock clock;

  /// Shared dated completion writer.
  final CompletionRepository completionRepository;

  /// Reminder scheduler for the habit lifecycle.
  final ReminderRepository? reminders;
  final GamificationService? gamification;
  static const _uuid = Uuid();

  @override
  Stream<List<HabitItem>> watchHabits(HabitQuery query) {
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
            ),
          ),
        ])..where(
          database.commitments.type.equals(CommitmentType.habit.name) &
              database.commitments.status.equals(CommitmentStatus.active.name) &
              database.commitments.recurrenceType
                  .equals(RecurrenceType.none.name)
                  .not(),
        );
    return joined.watch().map((rows) {
      final grouped = <String, (Commitment, Category?, List<Completion>)>{};
      for (final row in rows) {
        final commitment = CommitmentMapper.fromRow(
          row.readTable(database.commitments),
        );
        final categoryRow = row.readTableOrNull(database.categories);
        final completionRow = row.readTableOrNull(database.completions);
        final record = grouped.putIfAbsent(
          commitment.id,
          () => (
            commitment,
            categoryRow == null ? null : CategoryMapper.fromRow(categoryRow),
            <Completion>[],
          ),
        );
        if (completionRow != null) {
          record.$3.add(CompletionMapper.fromRow(completionRow));
        }
      }
      var items = grouped.values
          .map(
            (entry) => HabitItem(
              commitment: entry.$1,
              category: entry.$2,
              completions: List.unmodifiable(entry.$3),
            ),
          )
          .toList();
      if (query.filter == HabitFilter.dueToday) {
        items = items
            .where((item) => item.commitment.isDueOn(query.today))
            .toList();
      }
      if (query.filter == HabitFilter.completedToday) {
        items = items
            .where(
              (item) =>
                  item.commitment.isDueOn(query.today) &&
                  item.isCompletedOn(query.today),
            )
            .toList();
      }
      items.sort(
        (a, b) => a.commitment.createdAt.compareTo(b.commitment.createdAt),
      );
      return items;
    });
  }

  @override
  Future<HabitItem?> getById(String id) async {
    final row =
        await (database.select(database.commitments)..where(
              (item) =>
                  item.id.equals(id) &
                  item.type.equals(CommitmentType.habit.name) &
                  item.status.equals(CommitmentStatus.active.name),
            ))
            .getSingleOrNull();
    if (row == null || row.recurrenceType == RecurrenceType.none) return null;
    final categoryRow = row.categoryId == null
        ? null
        : await (database.select(database.categories)
                ..where((category) => category.id.equals(row.categoryId!)))
              .getSingleOrNull();
    final completionRows = await (database.select(
      database.completions,
    )..where((completion) => completion.commitmentId.equals(id))).get();
    return HabitItem(
      commitment: CommitmentMapper.fromRow(row),
      category: categoryRow == null
          ? null
          : CategoryMapper.fromRow(categoryRow),
      completions: completionRows
          .map(CompletionMapper.fromRow)
          .toList(growable: false),
    );
  }

  @override
  Future<Commitment> create({
    required String title,
    String? notes,
    required CalendarDate startDate,
    required Recurrence recurrence,
    int targetCount = 1,
    Priority priority = Priority.none,
    String? categoryId,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || cleanTitle.length > 120) {
      throw const ValidationException(
        'Habit name must contain 1 to 120 characters.',
      );
    }
    if (recurrence.type == RecurrenceType.none) {
      throw const ValidationException(
        'Choose a recurring schedule for this habit.',
      );
    }
    if (targetCount < 1) {
      throw const ValidationException('Daily target must be at least 1.');
    }
    final cleanNotes = notes?.trim();
    final now = clock.now().toUtc();
    final habit = Commitment(
      id: _uuid.v4(),
      type: CommitmentType.habit,
      title: cleanTitle,
      notes: cleanNotes == null || cleanNotes.isEmpty ? null : cleanNotes,
      categoryId: categoryId,
      priority: priority,
      startDate: startDate,
      recurrence: recurrence,
      targetCount: targetCount,
      createdAt: now,
      updatedAt: now,
    );
    await database
        .into(database.commitments)
        .insert(CommitmentMapper.toCompanion(habit));
    return habit;
  }

  @override
  Future<Commitment> update(Commitment habit) async {
    if (habit.type != CommitmentType.habit ||
        habit.recurrence.type == RecurrenceType.none) {
      throw const ValidationException('Habits must have a recurring schedule.');
    }
    final title = habit.title.trim();
    if (title.isEmpty || title.length > 120 || habit.targetCount < 1) {
      throw const ValidationException('Check the habit name and daily target.');
    }
    final notes = habit.notes?.trim();
    final value = habit.copyWith(
      title: title,
      notes: notes,
      clearNotes: notes == null || notes.isEmpty,
      updatedAt: clock.now().toUtc(),
    );
    final changed =
        await (database.update(database.commitments)..where(
              (row) =>
                  row.id.equals(value.id) &
                  row.type.equals(CommitmentType.habit.name),
            ))
            .write(CommitmentMapper.toCompanion(value));
    if (changed == 0) throw const NotFoundException('Habit not found.');
    try {
      await reminders?.refreshForCommitment(value.id);
    } catch (error) {
      // Scheduling errors must not reject a valid habit update.
      NotificationLog.error(
        'Reminder update for habit ${value.id} failed: $error',
      );
    }
    return value;
  }

  @override
  Future<void> archive(String id) async {
    final changed =
        await (database.update(database.commitments)..where(
              (row) =>
                  row.id.equals(id) &
                  row.type.equals(CommitmentType.habit.name),
            ))
            .write(
              CommitmentsCompanion(
                status: const Value(CommitmentStatus.archived),
                updatedAt: Value(clock.now().toUtc()),
              ),
            );
    if (changed == 0) throw const NotFoundException('Habit not found.');
    try {
      await reminders?.disable(id);
    } catch (error) {
      // Archived habits are also filtered during schedule restoration.
      NotificationLog.error(
        'Disabling reminder for archived habit failed: $error',
      );
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await reminders?.remove(id);
    } catch (error) {
      // The commitment cascade deletes the reminder row.
      NotificationLog.error(
        'Removing reminder for deleted habit failed: $error',
      );
    }
    final changed =
        await (database.delete(database.commitments)..where(
              (row) =>
                  row.id.equals(id) &
                  row.type.equals(CommitmentType.habit.name),
            ))
            .go();
    if (changed == 0) throw const NotFoundException('Habit not found.');
  }

  @override
  Future<void> recordCompletion({
    required String habitId,
    required CalendarDate date,
    required int count,
  }) async {
    final habit = await getById(habitId);
    if (habit == null) throw const NotFoundException('Habit not found.');
    if (count <= 0) {
      await completionRepository.remove(habitId, date);
      await gamification?.removeHabitReward(habitId, date);
      try {
        await reminders?.refreshForCommitment(habitId);
      } catch (error) {
        // Keep completion controls available offline.
        NotificationLog.error(
          'Reminder refresh after clearing completion failed: $error',
        );
      }
      return;
    }
    await completionRepository.record(
      commitmentId: habitId,
      date: date,
      status: CompletionStatus.done,
      count: count.clamp(1, 1000000),
    );
    final updatedHabit = await getById(habitId);
    if (updatedHabit != null && count >= updatedHabit.commitment.targetCount) {
      await gamification?.awardHabit(habitId, date);
    } else {
      await gamification?.removeHabitReward(habitId, date);
    }
    try {
      await reminders?.refreshForCommitment(habitId);
    } catch (error) {
      // Keep completion controls available offline.
      NotificationLog.error(
        'Reminder refresh after recording completion failed: $error',
      );
    }
  }

  @override
  Future<void> removeCompletion(String habitId, CalendarDate date) async {
    await completionRepository.remove(habitId, date);
    await gamification?.removeHabitReward(habitId, date);
    try {
      await reminders?.refreshForCommitment(habitId);
    } catch (error) {
      // Keep history edits available when notifications fail.
      NotificationLog.error(
        'Reminder refresh after history edit failed: $error',
      );
    }
  }
}
