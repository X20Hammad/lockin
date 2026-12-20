// Drift repository for daily Top 3 selections.

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/exceptions.dart';
import '../domain/daily_top_three_item.dart';
import '../domain/daily_top_three_repository.dart';

/// SQLite implementation of [DailyTopThreeRepository].
final class DriftDailyTopThreeRepository implements DailyTopThreeRepository {
  /// Creates a Top 3 repository.
  const DriftDailyTopThreeRepository(this.database);

  /// Shared Drift database.
  final AppDatabase database;
  static const _uuid = Uuid();

  @override
  Stream<List<DailyTopThreeItem>> watchForDate(CalendarDate date) =>
      _query(date).watch().map(_map);
  @override
  Future<List<DailyTopThreeItem>> getForDate(CalendarDate date) async =>
      _map(await _query(date).get());
  JoinedSelectStatement _query(CalendarDate date) =>
      database.select(database.dailyTopThree).join([
          innerJoin(
            database.commitments,
            database.commitments.id.equalsExp(
              database.dailyTopThree.commitmentId,
            ),
          ),
        ])
        ..where(
          database.dailyTopThree.date.equals(date.format()) &
              database.commitments.type.equals(CommitmentType.task.name) &
              database.commitments.status.equals(CommitmentStatus.active.name),
        )
        ..orderBy([OrderingTerm.asc(database.dailyTopThree.position)]);
  List<DailyTopThreeItem> _map(List<TypedResult> rows) => rows
      .map((row) {
        final selection = row.readTable(database.dailyTopThree);
        return DailyTopThreeItem(
          id: selection.id,
          date: CalendarDate.parse(selection.date),
          commitmentId: selection.commitmentId,
          position: selection.position,
        );
      })
      .toList(growable: false);

  Future<void> _assertTask(String taskId) async {
    final task =
        await (database.select(database.commitments)..where(
              (row) =>
                  row.id.equals(taskId) &
                  row.type.equals(CommitmentType.task.name) &
                  row.status.equals(CommitmentStatus.active.name),
            ))
            .getSingleOrNull();
    if (task == null) throw const NotFoundException('Choose an active task.');
  }

  @override
  Future<void> addTask(CalendarDate date, String taskId) async {
    await database.transaction(() async {
      await _assertTask(taskId);
      await _normalizeForDate(date);
      final existing = await getForDate(date);
      if (existing.any((item) => item.commitmentId == taskId)) return;
      if (existing.length >= 3) {
        throw const ValidationException(
          'The daily Top 3 can contain at most three tasks.',
        );
      }
      await database
          .into(database.dailyTopThree)
          .insert(
            DailyTopThreeCompanion.insert(
              id: _uuid.v4(),
              date: date.format(),
              commitmentId: taskId,
              position: existing.length + 1,
            ),
          );
    });
  }

  Future<void> _normalizeForDate(CalendarDate date) async {
    final query =
        database.select(database.dailyTopThree).join([
            leftOuterJoin(
              database.commitments,
              database.commitments.id.equalsExp(
                database.dailyTopThree.commitmentId,
              ),
            ),
          ])
          ..where(database.dailyTopThree.date.equals(date.format()))
          ..orderBy([OrderingTerm.asc(database.dailyTopThree.position)]);
    final rows = await query.get();
    final available = <DailyTopThreeRow>[];
    for (final result in rows) {
      final selection = result.readTable(database.dailyTopThree);
      final commitment = result.readTableOrNull(database.commitments);
      if (commitment == null ||
          commitment.type != CommitmentType.task ||
          commitment.status != CommitmentStatus.active) {
        continue;
      }
      available.add(selection);
    }
    final needsNormalization =
        available.length != rows.length ||
        available.asMap().entries.any(
          (entry) => entry.value.position != entry.key + 1,
        );
    if (!needsNormalization) return;
    await (database.delete(
      database.dailyTopThree,
    )..where((row) => row.date.equals(date.format()))).go();
    for (var index = 0; index < available.length; index++) {
      final item = available[index];
      await database
          .into(database.dailyTopThree)
          .insert(
            DailyTopThreeCompanion.insert(
              id: item.id,
              date: date.format(),
              commitmentId: item.commitmentId,
              position: index + 1,
            ),
          );
    }
  }

  @override
  Future<void> removeTask(CalendarDate date, String taskId) async {
    await database.transaction(() async {
      final current = await getForDate(date);
      final remaining = current
          .where((item) => item.commitmentId != taskId)
          .toList();
      await (database.delete(
        database.dailyTopThree,
      )..where((row) => row.date.equals(date.format()))).go();
      await _insertInOrder(
        date,
        remaining.map((item) => item.commitmentId).toList(),
      );
    });
  }

  @override
  Future<void> reorder(CalendarDate date, List<String> taskIds) async {
    if (taskIds.length > 3 || taskIds.toSet().length != taskIds.length) {
      throw const ValidationException(
        'Top 3 order must contain up to three unique tasks.',
      );
    }
    await database.transaction(() async {
      final current = (await getForDate(date))
          .map((item) => item.commitmentId)
          .toSet();
      if (current.length != taskIds.length || !current.containsAll(taskIds)) {
        throw const ValidationException(
          'Reorder only the tasks already selected for this date.',
        );
      }
      for (final id in taskIds) {
        await _assertTask(id);
      }
      await (database.delete(
        database.dailyTopThree,
      )..where((row) => row.date.equals(date.format()))).go();
      await _insertInOrder(date, taskIds);
    });
  }

  Future<void> _insertInOrder(CalendarDate date, List<String> ids) async {
    for (var index = 0; index < ids.length; index++) {
      await database
          .into(database.dailyTopThree)
          .insert(
            DailyTopThreeCompanion.insert(
              id: _uuid.v4(),
              date: date.format(),
              commitmentId: ids[index],
              position: index + 1,
            ),
          );
    }
  }
}
