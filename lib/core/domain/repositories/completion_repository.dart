// Public completion repository contract exposing domain entities only.

import '../calendar_date.dart';
import '../completion.dart';
import '../enums.dart';

/// Reads and writes dated completion history.
abstract interface class CompletionRepository {
  /// Inserts or replaces the record for the commitment and day.
  Future<Completion> record({
    required String commitmentId,
    required CalendarDate date,
    CompletionStatus status = CompletionStatus.done,
    int count = 1,
    String? note,
  });

  /// Removes the record for a commitment and day.
  Future<void> remove(String commitmentId, CalendarDate date);

  /// Removes every dated record for a commitment.
  Future<void> clearForCommitment(String commitmentId);

  /// Gets a commitment's records ordered by date, optionally bounded inclusively.
  Future<List<Completion>> getForCommitment(
    String commitmentId, {
    CalendarDate? from,
    CalendarDate? to,
  });

  /// Watches every record for [date].
  Stream<List<Completion>> watchForDate(CalendarDate date);

  /// Watches all records in an inclusive date range.
  Stream<List<Completion>> watchInRange(CalendarDate from, CalendarDate to);

  /// Watches a commitment's records in an inclusive optional date range.
  Stream<List<Completion>> watchForCommitment(
    String commitmentId, {
    CalendarDate? from,
    CalendarDate? to,
  });
}
