// Saved Open Library books and local reading progress.

import 'package:drift/drift.dart';

@DataClassName('ReadingBookRow')
class ReadingBooks extends Table {
  @override
  String get tableName => 'reading_books';

  TextColumn get workKey => text()();
  TextColumn get title => text()();
  TextColumn get authors => text().withDefault(const Constant('[]'))();
  TextColumn get subjects => text().withDefault(const Constant('[]'))();
  TextColumn get isbn => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get openLibraryUrl => text()();
  IntColumn get coverId => integer().nullable()();
  IntColumn get firstPublicationYear => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('want_to_read'))();
  IntColumn get progressPages => integer().withDefault(const Constant(0))();
  IntColumn get totalPages => integer().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {workKey};
}
