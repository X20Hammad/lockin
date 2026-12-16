// Public commitment repository contract and query filter.

import '../calendar_date.dart';
import '../commitment.dart';
import '../enums.dart';

/// Optional commitment query constraints.
final class CommitmentFilter {
  /// Creates a commitment filter; active status is the default.
  const CommitmentFilter({
    this.type,
    this.status = CommitmentStatus.active,
    this.categoryId,
    this.parentId,
    this.newestFirst = true,
  });

  /// Optional commitment kind.
  final CommitmentType? type;

  /// Status to select; pass null to include every status.
  final CommitmentStatus? status;

  /// Optional category UUID.
  final String? categoryId;

  /// Optional parent UUID.
  final String? parentId;

  /// Whether newest created commitments are listed first.
  final bool newestFirst;
}

/// Reads and writes task and habit commitments.
abstract interface class CommitmentRepository {
  /// Inserts a commitment and assigns clock timestamps.
  Future<Commitment> create(Commitment commitment);

  /// Updates a commitment and refreshes updatedAt.
  Future<Commitment> update(Commitment commitment);

  /// Gets a commitment by UUID.
  Future<Commitment?> getById(String id);

  /// Watches a single commitment by UUID.
  Stream<Commitment?> watchById(String id);

  /// Watches commitments matching [filter].
  Stream<List<Commitment>> watchAll([
    CommitmentFilter filter = const CommitmentFilter(),
  ]);

  /// Watches recurring commitments due on [date].
  Stream<List<Commitment>> watchDueOn(CalendarDate date);

  /// Archives the commitment with [id].
  Future<void> archive(String id);

  /// Restores the commitment with [id].
  Future<void> unarchive(String id);

  /// Hard-deletes the commitment and completion records.
  Future<void> delete(String id);
}
