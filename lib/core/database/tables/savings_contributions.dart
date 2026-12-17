// Manual savings contributions for savings goals.

import 'package:drift/drift.dart';

import 'savings_goals.dart';

@DataClassName('SavingsContributionRow')
class SavingsContributions extends Table {
  @override
  String get tableName => 'savings_contributions';

  TextColumn get id => text()();
  TextColumn get goalId =>
      text().references(SavingsGoals, #id, onDelete: KeyAction.cascade)();
  IntColumn get amountMinor => integer()();
  TextColumn get date => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
