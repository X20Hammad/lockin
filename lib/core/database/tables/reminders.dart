// Drift schema for one-time task and recurring habit reminders.

import 'package:drift/drift.dart';

import 'commitments.dart';

/// A single notification preference associated with one commitment.
@DataClassName('ReminderRow')
class Reminders extends Table {
  @override
  String get tableName => 'reminders';
  TextColumn get id => text()();
  TextColumn get commitmentId =>
      text().references(Commitments, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get scheduledAt => dateTime().nullable()();
  IntColumn get hour => integer().nullable()();
  IntColumn get minute => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  @override
  Set<Column<Object>> get primaryKey => {id};
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {commitmentId},
  ];
  @override
  List<String> get customConstraints => [
    'CHECK ((type = \'oneTime\' AND scheduled_at IS NOT NULL AND hour IS NULL AND minute IS NULL) OR (type = \'habit\' AND scheduled_at IS NULL AND hour IS NOT NULL AND hour BETWEEN 0 AND 23 AND minute IS NOT NULL AND minute BETWEEN 0 AND 59))',
  ];
}
