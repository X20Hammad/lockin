// Drift table for persistent achievement unlock history.

import 'package:drift/drift.dart';

@DataClassName('AchievementRow')
class Achievements extends Table {
  @override
  String get tableName => 'achievements';

  TextColumn get achievementId => text()();
  DateTimeColumn get unlockedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {achievementId};
}
