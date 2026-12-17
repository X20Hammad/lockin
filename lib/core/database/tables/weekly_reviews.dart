// Drift schema for saved weekly reflection entries.

import 'package:drift/drift.dart';

/// One user-authored review for a Monday-start week.
@DataClassName('WeeklyReviewRow')
class WeeklyReviews extends Table {
  @override
  String get tableName => 'weekly_reviews';
  TextColumn get id => text()();
  TextColumn get weekStart => text()();
  TextColumn get wins => text().withDefault(const Constant(''))();
  TextColumn get improvements => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  @override
  Set<Column<Object>> get primaryKey => {id};
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {weekStart},
  ];
}
