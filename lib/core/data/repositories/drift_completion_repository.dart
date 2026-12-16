// Drift-backed implementation of the completion repository.

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../database/app_database.dart';
import '../../domain/calendar_date.dart';
import '../../domain/clock.dart';
import '../../domain/completion.dart';
import '../../domain/enums.dart';
import '../../domain/exceptions.dart';
import '../../domain/repositories/completion_repository.dart';
import '../mappers/completion_mapper.dart';
import 'repository_helpers.dart';

/// SQLite implementation of [CompletionRepository].
final class DriftCompletionRepository implements CompletionRepository {
  /// Creates a repository using [database] and [clock].
  DriftCompletionRepository(this.database, this.clock);

  /// Database accessed by this repository.
  final AppDatabase database;

  /// Timestamp source.
  final Clock clock;
  static const Uuid _uuid = Uuid();

  @override
  Future<Completion> record({
    required String commitmentId,
    required CalendarDate date,
    CompletionStatus status = CompletionStatus.done,
    int count = 1,
    String? note,
  }) async {
    if (count < 1) throw const ValidationException('count must be at least 1');
    final createdAt = clock.now().toUtc();
    return translateWrite(
      () => database.transaction(() async {
        final existing =
            await (database.select(database.completions)..where(
                  (row) =>
                      row.commitmentId.equals(commitmentId) &
                      row.date.equals(date.format()),
                ))
                .getSingleOrNull();
        final value = Completion(
          id: existing?.id ?? _uuid.v4(),
          commitmentId: commitmentId,
          date: date,
          status: status,
          count: count,
          note: note,
          completedAt: createdAt,
        );
        if (existing == null) {
          await database
              .into(database.completions)
              .insert(CompletionMapper.toCompanion(value));
        } else {
          await (database.update(database.completions)
                ..where((row) => row.id.equals(existing.id)))
              .write(CompletionMapper.toCompanion(value));
        }
        return value;
      }),
    );
  }

  @override
  Future<void> remove(String commitmentId, CalendarDate date) async {
    await database.transaction(() async {
      await (database.delete(database.completions)..where(
            (row) =>
                row.commitmentId.equals(commitmentId) &
                row.date.equals(date.format()),
          ))
          .go();
    });
  }

  @override
  Future<void> clearForCommitment(String commitmentId) async {
    await database.transaction(() async {
      await (database.delete(database.completions)
            ..where((row) => row.commitmentId.equals(commitmentId)))
          .go();
    });
  }

  Expression<bool> _range(
    GeneratedColumn<String> column,
    CalendarDate? from,
    CalendarDate? to,
  ) {
    if (from != null && to != null) {
      return column.isBetweenValues(from.format(), to.format());
    }
    if (from != null) {
      return column.isBiggerOrEqualValue(from.format());
    }
    if (to != null) {
      return column.isSmallerOrEqualValue(to.format());
    }
    return const Constant(true);
  }

  @override
  Future<List<Completion>> getForCommitment(
    String commitmentId, {
    CalendarDate? from,
    CalendarDate? to,
  }) async {
    final query = database.select(database.completions)
      ..where(
        (row) =>
            row.commitmentId.equals(commitmentId) & _range(row.date, from, to),
      );
    query.orderBy([(row) => OrderingTerm.asc(row.date)]);
    return (await query.get())
        .map(CompletionMapper.fromRow)
        .toList(growable: false);
  }

  @override
  Stream<List<Completion>> watchForDate(CalendarDate date) {
    final query = database.select(database.completions)
      ..where((row) => row.date.equals(date.format()));
    return query.watch().map(
      (rows) => rows.map(CompletionMapper.fromRow).toList(growable: false),
    );
  }

  @override
  Stream<List<Completion>> watchInRange(CalendarDate from, CalendarDate to) {
    final query = database.select(database.completions)
      ..where((row) => _range(row.date, from, to));
    query.orderBy([(row) => OrderingTerm.asc(row.date)]);
    return query.watch().map(
      (rows) => rows.map(CompletionMapper.fromRow).toList(growable: false),
    );
  }

  @override
  Stream<List<Completion>> watchForCommitment(
    String commitmentId, {
    CalendarDate? from,
    CalendarDate? to,
  }) {
    final query = database.select(database.completions)
      ..where(
        (row) =>
            row.commitmentId.equals(commitmentId) & _range(row.date, from, to),
      );
    query.orderBy([(row) => OrderingTerm.asc(row.date)]);
    return query.watch().map(
      (rows) => rows.map(CompletionMapper.fromRow).toList(growable: false),
    );
  }
}
