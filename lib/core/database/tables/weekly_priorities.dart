// Drift schema for editable priorities attached to a weekly review.

import 'package:drift/drift.dart';

import 'weekly_reviews.dart';

/// Ordered next-week priorities deleted with their parent review.
@DataClassName('WeeklyPriorityRow')
class WeeklyPriorities extends Table {
  @override
  String get tableName => 'weekly_priorities';
  TextColumn get id => text()();
  TextColumn get reviewId =>
      text().references(WeeklyReviews, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 160)();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  IntColumn get position => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  @override
  Set<Column<Object>> get primaryKey => {id};
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {reviewId, position},
  ];
  @override
  List<String> get customConstraints => [
    'CHECK (length(title) BETWEEN 1 AND 160)',
    'CHECK (position >= 0)',
  ];
}
