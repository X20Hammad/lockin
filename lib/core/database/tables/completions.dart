// Drift schema for dated completion records.

import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import 'commitments.dart';

/// Completion history table.
@DataClassName('CompletionRow')
class Completions extends Table {
  @override
  String get tableName => 'completions';
  TextColumn get id => text()();
  TextColumn get commitmentId =>
      text().references(Commitments, #id, onDelete: KeyAction.cascade)();
  TextColumn get date => text()();
  TextColumn get status =>
      textEnum<CompletionStatus>().withDefault(const Constant('done'))();
  IntColumn get count => integer()
      .withDefault(const Constant(1))
      .check(const CustomExpression<bool>('count >= 1'))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get completedAt => dateTime()();
  @override
  List<String> get customConstraints => ['CHECK (count >= 1)'];
  @override
  Set<Column<Object>> get primaryKey => {id};
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {commitmentId, date},
  ];
}
