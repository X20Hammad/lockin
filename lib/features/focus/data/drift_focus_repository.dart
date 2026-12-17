// Drift focus session repository with durable running and paused timer state.

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/clock.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/exceptions.dart';
import '../domain/focus_repository.dart';
import '../domain/focus_session.dart';

/// SQLite implementation preserving focus history independently of tasks.
final class DriftFocusRepository implements FocusRepository {
  /// Creates a focus repository.
  DriftFocusRepository(this.database, this.clock);
  final AppDatabase database;
  final Clock clock;
  static const _uuid = Uuid();

  FocusSession _map(FocusSessionRow row, [CommitmentRow? task]) => FocusSession(
    id: row.id,
    commitmentId: row.commitmentId,
    taskTitle: row.taskTitle ?? task?.title,
    status: FocusSessionStatus.values.byName(row.status),
    plannedDurationSeconds: row.plannedDurationSeconds,
    elapsedSeconds: row.elapsedSeconds,
    startedAt: row.startedAt?.toUtc(),
    endsAt: row.endsAt?.toUtc(),
    createdAt: row.createdAt.toUtc(),
    completedAt: row.completedAt?.toUtc(),
  );

  Future<FocusSession> _get(String id) async {
    final query = database.select(database.focusSessions).join([
      leftOuterJoin(
        database.commitments,
        database.commitments.id.equalsExp(database.focusSessions.commitmentId),
      ),
    ])..where(database.focusSessions.id.equals(id));
    final row = (await query.getSingle());
    return _map(
      row.readTable(database.focusSessions),
      row.readTableOrNull(database.commitments),
    );
  }

  @override
  Stream<FocusSession?> watchActive() {
    final query =
        database.select(database.focusSessions).join([
            leftOuterJoin(
              database.commitments,
              database.commitments.id.equalsExp(
                database.focusSessions.commitmentId,
              ),
            ),
          ])
          ..where(
            database.focusSessions.status.isIn([
              FocusSessionStatus.running.name,
              FocusSessionStatus.paused.name,
            ]),
          )
          ..limit(1);
    return query.watch().map(
      (rows) => rows.isEmpty
          ? null
          : _map(
              rows.first.readTable(database.focusSessions),
              rows.first.readTableOrNull(database.commitments),
            ),
    );
  }

  @override
  Stream<List<FocusSession>> watchHistory() {
    final query =
        database.select(database.focusSessions).join([
            leftOuterJoin(
              database.commitments,
              database.commitments.id.equalsExp(
                database.focusSessions.commitmentId,
              ),
            ),
          ])
          ..where(
            database.focusSessions.status.isIn([
              FocusSessionStatus.completed.name,
              FocusSessionStatus.cancelled.name,
            ]),
          )
          ..orderBy([OrderingTerm.desc(database.focusSessions.createdAt)])
          ..limit(50);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => _map(
              row.readTable(database.focusSessions),
              row.readTableOrNull(database.commitments),
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Stream<List<FocusSession>> watchCompletedInRange(
    CalendarDate from,
    CalendarDate to,
  ) {
    final lower = DateTime(from.year, from.month, from.day).toUtc();
    final upper = DateTime(
      to.addDays(1).year,
      to.addDays(1).month,
      to.addDays(1).day,
    ).toUtc();
    final query =
        database.select(database.focusSessions).join([
            leftOuterJoin(
              database.commitments,
              database.commitments.id.equalsExp(
                database.focusSessions.commitmentId,
              ),
            ),
          ])
          ..where(
            database.focusSessions.status.equals(
                  FocusSessionStatus.completed.name,
                ) &
                database.focusSessions.completedAt.isBiggerOrEqualValue(lower) &
                database.focusSessions.completedAt.isSmallerThanValue(upper),
          )
          ..orderBy([OrderingTerm.asc(database.focusSessions.completedAt)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => _map(
              row.readTable(database.focusSessions),
              row.readTableOrNull(database.commitments),
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Future<FocusSession?> getActive() async {
    final query =
        database.select(database.focusSessions).join([
            leftOuterJoin(
              database.commitments,
              database.commitments.id.equalsExp(
                database.focusSessions.commitmentId,
              ),
            ),
          ])
          ..where(
            database.focusSessions.status.isIn([
              FocusSessionStatus.running.name,
              FocusSessionStatus.paused.name,
            ]),
          )
          ..limit(1);
    final rows = await query.get();
    return rows.isEmpty
        ? null
        : _map(
            rows.first.readTable(database.focusSessions),
            rows.first.readTableOrNull(database.commitments),
          );
  }

  @override
  Future<FocusSession> start({
    required int durationSeconds,
    String? commitmentId,
  }) async {
    if (durationSeconds < 60 || durationSeconds > 14400)
      throw const ValidationException(
        'Focus duration must be between 1 minute and 4 hours.',
      );
    return database.transaction(() async {
      if (await getActive() != null)
        throw const ValidationException(
          'Finish or cancel the active focus session first.',
        );
      String? selectedId = commitmentId;
      CommitmentRow? selectedTask;
      if (selectedId != null) {
        final task =
            await (database.select(database.commitments)..where(
                  (row) =>
                      row.id.equals(selectedId) &
                      row.type.equals(CommitmentType.task.name) &
                      row.status.equals(CommitmentStatus.active.name),
                ))
                .getSingleOrNull();
        if (task == null)
          throw const NotFoundException('Choose an active task.');
        selectedTask = task;
      }
      final now = clock.now().toUtc();
      final row = FocusSessionsCompanion.insert(
        id: _uuid.v4(),
        commitmentId: Value(selectedId),
        taskTitle: Value(selectedTask?.title),
        status: FocusSessionStatus.running.name,
        plannedDurationSeconds: durationSeconds,
        elapsedSeconds: const Value(0),
        startedAt: Value(now),
        endsAt: Value(now.add(Duration(seconds: durationSeconds))),
        createdAt: now,
      );
      await database.into(database.focusSessions).insert(row);
      return _map(
        await (database.select(
          database.focusSessions,
        )..where((item) => item.id.equals(row.id.value))).getSingle(),
        selectedTask,
      );
    });
  }

  Future<FocusSessionRow> _requireActive(String id) async {
    final row =
        await (database.select(database.focusSessions)..where(
              (item) =>
                  item.id.equals(id) &
                  item.status.isIn([
                    FocusSessionStatus.running.name,
                    FocusSessionStatus.paused.name,
                  ]),
            ))
            .getSingleOrNull();
    if (row == null)
      throw const NotFoundException('This focus session is no longer active.');
    return row;
  }

  int _elapsed(FocusSessionRow row) {
    if (row.status != FocusSessionStatus.running.name || row.endsAt == null)
      return row.elapsedSeconds;
    final milliseconds = row.endsAt!
        .toUtc()
        .difference(clock.now().toUtc())
        .inMilliseconds;
    final remaining = ((milliseconds + 999) ~/ 1000).clamp(
      0,
      row.plannedDurationSeconds,
    );
    return row.plannedDurationSeconds - remaining;
  }

  @override
  Future<FocusSession> pause(String id) async {
    final row = await _requireActive(id);
    if (row.status != FocusSessionStatus.running.name)
      throw const ValidationException('This session is already paused.');
    if (row.endsAt != null &&
        !row.endsAt!.toUtc().isAfter(clock.now().toUtc())) {
      await completeIfExpired();
      return _get(id);
    }
    final elapsed = _elapsed(row);
    await (database.update(
      database.focusSessions,
    )..where((item) => item.id.equals(id))).write(
      FocusSessionsCompanion(
        status: const Value('paused'),
        elapsedSeconds: Value(elapsed),
        endsAt: const Value(null),
      ),
    );
    return _get(id);
  }

  @override
  Future<FocusSession> resume(String id) async {
    final row = await _requireActive(id);
    if (row.status != FocusSessionStatus.paused.name)
      throw const ValidationException('Pause this session before resuming.');
    final remaining = row.plannedDurationSeconds - row.elapsedSeconds;
    final now = clock.now().toUtc();
    await (database.update(
      database.focusSessions,
    )..where((item) => item.id.equals(id))).write(
      FocusSessionsCompanion(
        status: const Value('running'),
        startedAt: Value(row.startedAt ?? now),
        endsAt: Value(now.add(Duration(seconds: remaining))),
      ),
    );
    return _get(id);
  }

  @override
  Future<FocusSession> finish(String id) =>
      _close(id, FocusSessionStatus.completed);

  @override
  Future<FocusSession> cancel(String id) =>
      _close(id, FocusSessionStatus.cancelled);

  Future<FocusSession> _close(String id, FocusSessionStatus status) async {
    final row = await _requireActive(id);
    final now = clock.now().toUtc();
    final elapsed = _elapsed(row).clamp(0, row.plannedDurationSeconds);
    final completed = status == FocusSessionStatus.completed
        ? Value(now)
        : const Value<DateTime?>(null);
    await (database.update(
      database.focusSessions,
    )..where((item) => item.id.equals(id))).write(
      FocusSessionsCompanion(
        status: Value(status.name),
        elapsedSeconds: Value(elapsed),
        endsAt: const Value(null),
        completedAt: completed,
      ),
    );
    return _get(id);
  }

  @override
  Future<FocusSession?> completeIfExpired() async =>
      database.transaction(() async {
        final session = await getActive();
        if (session == null ||
            session.status != FocusSessionStatus.running ||
            session.endsAt == null ||
            session.endsAt!.isAfter(clock.now().toUtc()))
          return null;
        final row = await _requireActive(session.id);
        await (database.update(
          database.focusSessions,
        )..where((item) => item.id.equals(row.id))).write(
          FocusSessionsCompanion(
            status: const Value('completed'),
            elapsedSeconds: Value(row.plannedDurationSeconds),
            endsAt: const Value(null),
            completedAt: Value(clock.now().toUtc()),
          ),
        );
        return _get(row.id);
      });
}
