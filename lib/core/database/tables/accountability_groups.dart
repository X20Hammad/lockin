// Local-first accountability groups.

import 'package:drift/drift.dart';

@DataClassName('AccountabilityGroupRow')
class AccountabilityGroups extends Table {
  @override
  String get tableName => 'accountability_groups';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
