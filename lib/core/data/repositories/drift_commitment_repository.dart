// Drift-backed implementation of the commitment repository.

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../database/app_database.dart';
import '../../domain/calendar_date.dart';
import '../../domain/clock.dart';
import '../../domain/commitment.dart';
import '../../domain/enums.dart';
import '../../domain/exceptions.dart';
import '../../domain/repositories/commitment_repository.dart';
import '../mappers/commitment_mapper.dart';
import 'repository_helpers.dart';

/// SQLite implementation of [CommitmentRepository].
final class DriftCommitmentRepository implements CommitmentRepository {
  /// Creates a repository using [database] and [clock].
  DriftCommitmentRepository(this.database, this.clock);

  /// Database accessed by this repository.
  final AppDatabase database;

  /// Timestamp source.
  final Clock clock;
  static const Uuid _uuid = Uuid();

  @override
  Future<Commitment> create(Commitment commitment) async {
    validateText(commitment.title, 'Title', 120);
    if (commitment.targetCount < 1) {
      throw const ValidationException('targetCount must be at least 1');
    }
    final now = clock.now().toUtc();
    final value = commitment.copyWith(
      id: commitment.id.isEmpty ? _uuid.v4() : commitment.id,
      createdAt: now,
      updatedAt: now,
    );
    await translateWrite(
      () => database
          .into(database.commitments)
          .insert(CommitmentMapper.toCompanion(value)),
    );
    return value;
  }

  @override
  Future<Commitment> update(Commitment commitment) async {
    validateText(commitment.title, 'Title', 120);
    if (commitment.targetCount < 1) {
      throw const ValidationException('targetCount must be at least 1');
    }
    final value = commitment.copyWith(updatedAt: clock.now().toUtc());
    return translateWrite(() async {
      final count =
          await (database.update(database.commitments)
                ..where((row) => row.id.equals(value.id)))
              .write(CommitmentMapper.toCompanion(value));
      if (count == 0) throw const NotFoundException('Commitment not found');
      return value;
    });
  }

  @override
  Future<Commitment?> getById(String id) async {
    final row = await (database.select(
      database.commitments,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    return row == null ? null : CommitmentMapper.fromRow(row);
  }

  @override
  Stream<Commitment?> watchById(String id) =>
      (database.select(database.commitments)..where((row) => row.id.equals(id)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : CommitmentMapper.fromRow(row));

  @override
  Stream<List<Commitment>> watchAll([
    CommitmentFilter filter = const CommitmentFilter(),
  ]) {
    final query = database.select(database.commitments);
    if (filter.type != null) {
      query.where((row) => row.type.equals(filter.type!.name));
    }
    if (filter.status != null) {
      query.where((row) => row.status.equals(filter.status!.name));
    }
    if (filter.categoryId != null) {
      query.where((row) => row.categoryId.equals(filter.categoryId!));
    }
    if (filter.parentId != null) {
      query.where((row) => row.parentId.equals(filter.parentId!));
    }
    query.orderBy([
      (row) => OrderingTerm(
        expression: row.createdAt,
        mode: filter.newestFirst ? OrderingMode.desc : OrderingMode.asc,
      ),
    ]);
    return query.watch().map(
      (rows) => rows.map(CommitmentMapper.fromRow).toList(growable: false),
    );
  }

  @override
  Stream<List<Commitment>> watchDueOn(CalendarDate date) => watchAll().map(
    (items) =>
        items.where((item) => item.isDueOn(date)).toList(growable: false),
  );

  Future<void> _setStatus(String id, CommitmentStatus status) async {
    await translateWrite(() async {
      final count =
          await (database.update(
            database.commitments,
          )..where((row) => row.id.equals(id))).write(
            CommitmentsCompanion(
              status: Value(status),
              updatedAt: Value(clock.now().toUtc()),
            ),
          );
      if (count == 0) throw const NotFoundException('Commitment not found');
    });
  }

  @override
  Future<void> archive(String id) => _setStatus(id, CommitmentStatus.archived);
  @override
  Future<void> unarchive(String id) => _setStatus(id, CommitmentStatus.active);

  @override
  Future<void> delete(String id) async {
    await translateWrite(
      () => database.transaction(() async {
        final count = await (database.delete(
          database.commitments,
        )..where((row) => row.id.equals(id))).go();
        if (count == 0) throw const NotFoundException('Commitment not found');
      }),
    );
  }
}
