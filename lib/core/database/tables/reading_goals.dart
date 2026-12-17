// Monthly and yearly personal reading targets.

import 'package:drift/drift.dart';

@DataClassName('ReadingGoalRow')
class ReadingGoals extends Table {
  @override
  String get tableName => 'reading_goals';

  TextColumn get periodKey => text()();
  TextColumn get periodType => text()();
  IntColumn get targetBooks => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {periodKey};
}
