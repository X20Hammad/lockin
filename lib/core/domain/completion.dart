// Immutable dated completion record entity.

import 'calendar_date.dart';
import 'enums.dart';

/// A completion outcome for one commitment on one local calendar day.
final class Completion {
  /// Creates a completion record.
  const Completion({
    required this.id,
    required this.commitmentId,
    required this.date,
    this.status = CompletionStatus.done,
    this.count = 1,
    this.note,
    required this.completedAt,
  });

  /// Stable UUID.
  final String id;

  /// Owning commitment UUID.
  final String commitmentId;

  /// Local calendar date this record belongs to.
  final CalendarDate date;

  /// Recorded outcome.
  final CompletionStatus status;

  /// Number of repetitions recorded on this day.
  final int count;

  /// Optional note.
  final String? note;

  /// Real UTC instant when recorded.
  final DateTime completedAt;

  /// Copies this completion with selected fields replaced.
  Completion copyWith({
    String? id,
    String? commitmentId,
    CalendarDate? date,
    CompletionStatus? status,
    int? count,
    String? note,
    bool clearNote = false,
    DateTime? completedAt,
  }) => Completion(
    id: id ?? this.id,
    commitmentId: commitmentId ?? this.commitmentId,
    date: date ?? this.date,
    status: status ?? this.status,
    count: count ?? this.count,
    note: clearNote ? null : note ?? this.note,
    completedAt: completedAt ?? this.completedAt,
  );
  @override
  bool operator ==(Object other) =>
      other is Completion &&
      id == other.id &&
      commitmentId == other.commitmentId &&
      date == other.date &&
      status == other.status &&
      count == other.count &&
      note == other.note &&
      completedAt == other.completedAt;
  @override
  int get hashCode =>
      Object.hash(id, commitmentId, date, status, count, note, completedAt);
  @override
  String toString() =>
      'Completion(id: $id, commitmentId: $commitmentId, date: $date, status: $status, count: $count)';
}
