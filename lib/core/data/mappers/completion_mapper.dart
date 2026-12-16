// Converts completion Drift rows to and from domain entities.

import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../../domain/calendar_date.dart';
import '../../domain/completion.dart';

/// Maps completion persistence objects and domain values.
final class CompletionMapper {
  /// Converts a database row to a domain completion.
  static Completion fromRow(CompletionRow row) => Completion(
    id: row.id,
    commitmentId: row.commitmentId,
    date: CalendarDate.parse(row.date),
    status: row.status,
    count: row.count,
    note: row.note,
    completedAt: row.completedAt.toUtc(),
  );

  /// Converts a domain completion to an insert/update companion.
  static CompletionsCompanion toCompanion(Completion value) =>
      CompletionsCompanion.insert(
        id: value.id,
        commitmentId: value.commitmentId,
        date: value.date.format(),
        status: Value(value.status),
        count: Value(value.count),
        note: Value(value.note),
        completedAt: value.completedAt.toUtc(),
      );
}
