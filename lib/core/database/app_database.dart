// Drift database schema, migrations, and SQLite connection setup.

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/enums.dart';
import 'converters/calendar_date_converter.dart';
import 'tables/categories.dart';
import 'tables/commitments.dart';
import 'tables/completions.dart';
part 'app_database.g.dart';

/// Local database for categories, commitments, and completion history.
@DriftDatabase(tables: [Categories, Commitments, Completions])
class AppDatabase extends _$AppDatabase {
  List<TypeConverter<dynamic, dynamic>> get typeConverters => [
    const CalendarDateConverter(),
  ];

  /// Opens the persistent production database.
  AppDatabase() : super(driftDatabase(name: 'lockin'));

  /// Opens a database using a caller-supplied executor, commonly in-memory.
  AppDatabase.forExecutor(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX commitments_category_id ON commitments (category_id)',
      );
      await customStatement(
        'CREATE INDEX commitments_type_status ON commitments (type, status)',
      );
      await customStatement(
        'CREATE INDEX completions_date ON completions (date)',
      );
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onUpgrade: (m, from, to) async {
      // Future modules bump schemaVersion and add ordered, step-by-step migrations here.
    },
  );
}
