// User-managed savings targets.

import 'package:drift/drift.dart';

@DataClassName('SavingsGoalRow')
class SavingsGoals extends Table {
  @override
  String get tableName => 'savings_goals';

  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get targetMinor => integer()();
  TextColumn get targetDate => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get currencyCode => text().withDefault(const Constant('PKR'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
