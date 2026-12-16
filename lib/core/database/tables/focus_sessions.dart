// Drift schema for durable focus timer sessions and history.

import 'package:drift/drift.dart';

import 'commitments.dart';

/// Persisted focus sessions; commitment deletion preserves session history.
@DataClassName('FocusSessionRow')
class FocusSessions extends Table {
  @override
  String get tableName => 'focus_sessions';
  TextColumn get id => text()();
  TextColumn get commitmentId => text().nullable().references(
    Commitments,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get taskTitle => text().nullable()();
  TextColumn get status => text()();
  IntColumn get plannedDurationSeconds => integer()();
  IntColumn get elapsedSeconds => integer().withDefault(const Constant(0))();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get endsAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  @override
  Set<Column<Object>> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'CHECK (planned_duration_seconds BETWEEN 60 AND 14400)',
    'CHECK (elapsed_seconds >= 0 AND elapsed_seconds <= planned_duration_seconds)',
    'CHECK (status IN (\'running\', \'paused\', \'completed\', \'cancelled\'))',
  ];
}
