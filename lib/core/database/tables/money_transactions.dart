// Locally stored personal finance transactions in PKR minor units.

import 'package:drift/drift.dart';

@DataClassName('MoneyTransactionRow')
class MoneyTransactions extends Table {
  @override
  String get tableName => 'money_transactions';

  TextColumn get id => text()();
  TextColumn get type => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get category => text()();
  TextColumn get date => text()();
  TextColumn get description => text().nullable()();
  TextColumn get currencyCode => text().withDefault(const Constant('PKR'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
