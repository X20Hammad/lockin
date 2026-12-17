// Local labels for members managed inside accountability groups.

import 'package:drift/drift.dart';

import 'accountability_groups.dart';

@DataClassName('AccountabilityMemberRow')
class AccountabilityMembers extends Table {
  @override
  String get tableName => 'accountability_members';

  TextColumn get id => text()();
  TextColumn get groupId => text().references(
    AccountabilityGroups,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get displayName => text()();
  TextColumn get role => text().withDefault(const Constant('member'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'UNIQUE(group_id, lower(display_name))',
  ];
}
