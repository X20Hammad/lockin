// Drift schema for user-defined commitment categories.

import 'package:drift/drift.dart';

/// Category metadata table.
@DataClassName('CategoryRow')
class Categories extends Table {
  @override
  String get tableName => 'categories';
  TextColumn get id => text()();
  TextColumn get name => text().unique().withLength(min: 1, max: 50)();
  IntColumn get colorValue => integer()();
  TextColumn get iconKey => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [];
}
