// Drift schema for the three daily task priorities.

import 'package:drift/drift.dart';

import 'commitments.dart';

/// Persisted task selections for a local calendar date.
@DataClassName('DailyTopThreeRow')
class DailyTopThree extends Table {
  @override
  String get tableName => 'daily_top_three';
  TextColumn get id => text()();
  TextColumn get date => text()();
  TextColumn get commitmentId =>
      text().references(Commitments, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  @override
  Set<Column<Object>> get primaryKey => {id};
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {date, position},
    {date, commitmentId},
  ];
  @override
  List<String> get customConstraints => ['CHECK (position BETWEEN 1 AND 3)'];
}
