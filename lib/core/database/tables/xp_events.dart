// Drift table for deduplicated productivity XP rewards.

import 'package:drift/drift.dart';

@DataClassName('XpEventRow')
class XpEvents extends Table {
  @override
  String get tableName => 'xp_events';

  TextColumn get id => text()();
  TextColumn get sourceType => text()();
  TextColumn get sourceId => text()();
  IntColumn get xp => integer()();
  DateTimeColumn get awardedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['UNIQUE(source_type, source_id)'];
}
