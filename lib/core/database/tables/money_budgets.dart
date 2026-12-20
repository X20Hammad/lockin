// Monthly expense budgets with month/year keys.

import 'package:drift/drift.dart';

@DataClassName('MoneyBudgetRow')
class MoneyBudgets extends Table {
  @override
  String get tableName => 'money_budgets';

  TextColumn get monthKey => text()();
  IntColumn get limitMinor => integer()();
  TextColumn get currencyCode => text().withDefault(const Constant('PKR'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {monthKey};
}
