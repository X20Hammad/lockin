// Local accountability challenge definitions and history.

import 'package:drift/drift.dart';

import 'accountability_groups.dart';

@DataClassName('AccountabilityChallengeRow')
class AccountabilityChallenges extends Table {
  @override
  String get tableName => 'accountability_challenges';

  TextColumn get id => text()();
  TextColumn get groupId => text().references(
    AccountabilityGroups,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get metric => text()();
  IntColumn get target => integer()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
