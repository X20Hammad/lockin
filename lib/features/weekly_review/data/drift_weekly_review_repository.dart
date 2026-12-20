// Drift repository for weekly reflections and their ordered priorities.

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/clock.dart';
import '../../../core/domain/exceptions.dart';
import '../domain/weekly_review.dart';
import '../domain/weekly_review_repository.dart';

/// SQLite implementation of [WeeklyReviewRepository].
final class DriftWeeklyReviewRepository implements WeeklyReviewRepository {
  /// Creates the weekly review repository.
  DriftWeeklyReviewRepository(this.database, this.clock);
  final AppDatabase database;
  final Clock clock;
  static const _uuid = Uuid();

  WeeklyReview _review(WeeklyReviewRow row) => WeeklyReview(
    id: row.id,
    weekStart: CalendarDate.parse(row.weekStart),
    wins: row.wins,
    improvements: row.improvements,
    createdAt: row.createdAt.toUtc(),
    updatedAt: row.updatedAt.toUtc(),
  );
  WeeklyPriority _priority(WeeklyPriorityRow row) => WeeklyPriority(
    id: row.id,
    reviewId: row.reviewId,
    title: row.title,
    completed: row.completed,
    position: row.position,
  );

  @override
  Stream<WeeklyReview?> watchReview(CalendarDate weekStart) =>
      (database.select(database.weeklyReviews)..where(
            (row) => row.weekStart.equals(_requireMonday(weekStart).format()),
          ))
          .watch()
          .map((rows) => rows.isEmpty ? null : _review(rows.single));

  @override
  Stream<List<WeeklyPriority>> watchPriorities(CalendarDate weekStart) {
    final query =
        database.select(database.weeklyPriorities).join([
            innerJoin(
              database.weeklyReviews,
              database.weeklyReviews.id.equalsExp(
                database.weeklyPriorities.reviewId,
              ),
            ),
          ])
          ..where(
            database.weeklyReviews.weekStart.equals(
              _requireMonday(weekStart).format(),
            ),
          )
          ..orderBy([OrderingTerm.asc(database.weeklyPriorities.position)]);
    return query.watch().map(
      (rows) => rows
          .map((row) => _priority(row.readTable(database.weeklyPriorities)))
          .toList(growable: false),
    );
  }

  Future<WeeklyReviewRow> _ensureReview(CalendarDate weekStart) async {
    final monday = _requireMonday(weekStart);
    final existing = await (database.select(
      database.weeklyReviews,
    )..where((row) => row.weekStart.equals(monday.format()))).getSingleOrNull();
    if (existing != null) return existing;
    final now = clock.now().toUtc();
    final id = _uuid.v4();
    await database
        .into(database.weeklyReviews)
        .insert(
          WeeklyReviewsCompanion.insert(
            id: id,
            weekStart: monday.format(),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return (database.select(
      database.weeklyReviews,
    )..where((row) => row.id.equals(id))).getSingle();
  }

  @override
  Future<WeeklyReview> saveReflection(
    CalendarDate weekStart,
    String wins,
    String improvements,
  ) async {
    return database.transaction(() async {
      final row = await _ensureReview(weekStart);
      await (database.update(
        database.weeklyReviews,
      )..where((item) => item.id.equals(row.id))).write(
        WeeklyReviewsCompanion(
          wins: Value(wins.trim()),
          improvements: Value(improvements.trim()),
          updatedAt: Value(clock.now().toUtc()),
        ),
      );
      return _review(
        await (database.select(
          database.weeklyReviews,
        )..where((item) => item.id.equals(row.id))).getSingle(),
      );
    });
  }

  @override
  Future<WeeklyPriority> addPriority(
    CalendarDate weekStart,
    String title,
  ) async {
    final clean = title.trim();
    if (clean.isEmpty || clean.length > 160)
      throw const ValidationException(
        'Enter a priority from 1 to 160 characters.',
      );
    return database.transaction(() async {
      final review = await _ensureReview(weekStart);
      final current = await (database.select(
        database.weeklyPriorities,
      )..where((row) => row.reviewId.equals(review.id))).get();
      final now = clock.now().toUtc();
      final id = _uuid.v4();
      await database
          .into(database.weeklyPriorities)
          .insert(
            WeeklyPrioritiesCompanion.insert(
              id: id,
              reviewId: review.id,
              title: clean,
              position: Value(current.length),
              createdAt: now,
              updatedAt: now,
            ),
          );
      return _priority(
        await (database.select(
          database.weeklyPriorities,
        )..where((row) => row.id.equals(id))).getSingle(),
      );
    });
  }

  @override
  Future<void> updatePriority(String id, String title) async {
    final clean = title.trim();
    if (clean.isEmpty || clean.length > 160)
      throw const ValidationException(
        'Enter a priority from 1 to 160 characters.',
      );
    final changed =
        await (database.update(
          database.weeklyPriorities,
        )..where((row) => row.id.equals(id))).write(
          WeeklyPrioritiesCompanion(
            title: Value(clean),
            updatedAt: Value(clock.now().toUtc()),
          ),
        );
    if (changed == 0)
      throw const NotFoundException(
        'This weekly priority is no longer available.',
      );
  }

  @override
  Future<void> setPriorityCompleted(String id, bool completed) async {
    final changed =
        await (database.update(
          database.weeklyPriorities,
        )..where((row) => row.id.equals(id))).write(
          WeeklyPrioritiesCompanion(
            completed: Value(completed),
            updatedAt: Value(clock.now().toUtc()),
          ),
        );
    if (changed == 0)
      throw const NotFoundException(
        'This weekly priority is no longer available.',
      );
  }

  @override
  Future<void> deletePriority(String id) async {
    await database.transaction(() async {
      final row = await (database.select(
        database.weeklyPriorities,
      )..where((item) => item.id.equals(id))).getSingleOrNull();
      if (row == null) return;
      await (database.delete(
        database.weeklyPriorities,
      )..where((item) => item.id.equals(id))).go();
      final remaining =
          await (database.select(database.weeklyPriorities)
                ..where((item) => item.reviewId.equals(row.reviewId))
                ..orderBy([(item) => OrderingTerm.asc(item.position)]))
              .get();
      await _setOrder(remaining.map((item) => item.id).toList());
    });
  }

  @override
  Future<void> reorderPriorities(
    CalendarDate weekStart,
    List<String> ids,
  ) async {
    await database.transaction(() async {
      final review =
          await (database.select(database.weeklyReviews)..where(
                (row) =>
                    row.weekStart.equals(_requireMonday(weekStart).format()),
              ))
              .getSingleOrNull();
      if (review == null && ids.isEmpty) return;
      if (review == null)
        throw const NotFoundException(
          'Save this week before ordering priorities.',
        );
      final current = await (database.select(
        database.weeklyPriorities,
      )..where((row) => row.reviewId.equals(review.id))).get();
      if (ids.length != current.length ||
          ids.toSet().length != ids.length ||
          !current.map((row) => row.id).toSet().containsAll(ids))
        throw const ValidationException(
          'Reorder the existing priorities for this week.',
        );
      await _setOrder(ids);
    });
  }

  Future<void> _setOrder(List<String> ids) async {
    for (var index = 0; index < ids.length; index++) {
      await (database.update(
        database.weeklyPriorities,
      )..where((row) => row.id.equals(ids[index]))).write(
        WeeklyPrioritiesCompanion(
          position: Value(index + 1000),
          updatedAt: Value(clock.now().toUtc()),
        ),
      );
    }
    for (var index = 0; index < ids.length; index++) {
      await (database.update(
        database.weeklyPriorities,
      )..where((row) => row.id.equals(ids[index]))).write(
        WeeklyPrioritiesCompanion(
          position: Value(index),
          updatedAt: Value(clock.now().toUtc()),
        ),
      );
    }
  }

  CalendarDate _requireMonday(CalendarDate date) {
    if (date.weekday != DateTime.monday)
      throw const ValidationException(
        'A weekly review must use its Monday start date.',
      );
    return date;
  }
}
