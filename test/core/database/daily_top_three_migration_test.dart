// Verifies a schema version 1 database upgrades to the current schema safely.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/core/data/repositories/drift_completion_repository.dart';
import 'package:lockin/core/database/app_database.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/domain/enums.dart';
import 'package:lockin/features/tasks/data/drift_task_repository.dart';

/// Tables introduced after schema version 1.
const _postVersionOneTables = <String>[
  'daily_top_three',
  'reminders',
  'focus_sessions',
  'weekly_reviews',
  'weekly_priorities',
  'xp_events',
  'achievements',
  'challenge_completions',
  'accountability_groups',
  'accountability_members',
  'accountability_challenges',
  'reading_books',
  'reading_goals',
  'money_transactions',
  'money_budgets',
  'savings_goals',
  'savings_contributions',
];

void main() {
  test(
    'version 1 data remains after upgrading to the current schema',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'lockin-migration-',
      );
      final file = File(
        '${directory.path}${Platform.pathSeparator}lockin.sqlite',
      );
      final clock = _MigrationClock(DateTime.utc(2026, 12, 16));
      final oldDatabase = AppDatabase.forExecutor(NativeDatabase(file));
      await oldDatabase.customSelect('SELECT 1').get();
      final taskRepository = DriftTaskRepository(oldDatabase, clock);
      final task = await taskRepository.create(title: 'Preserve me');
      final completionRepository = DriftCompletionRepository(
        oldDatabase,
        clock,
      );
      await completionRepository.record(
        commitmentId: task.id,
        date: CalendarDate(2026, 12, 16),
        status: CompletionStatus.done,
      );

      await _simulateVersionOneSchema(oldDatabase);
      await oldDatabase.close();

      final upgraded = AppDatabase.forExecutor(NativeDatabase(file));
      try {
        final rows = await upgraded
            .customSelect(
              'SELECT c.title, x.date FROM commitments c JOIN completions x ON x.commitment_id = c.id WHERE c.id = ?',
              variables: [Variable.withString(task.id)],
            )
            .get();
        expect(rows, hasLength(1));
        expect(rows.single.read<String>('title'), 'Preserve me');
        expect(rows.single.read<String>('date'), '2026-12-16');
        expect(
          await upgraded.customSelect('SELECT * FROM daily_top_three').get(),
          isEmpty,
        );

        final commitmentColumns = await _tableColumns(upgraded, 'commitments');
        expect(
          commitmentColumns,
          containsAll(['planned_start_minutes', 'planned_duration_minutes']),
        );
        final moneyColumns = await _tableColumns(
          upgraded,
          'money_transactions',
        );
        expect(moneyColumns, contains('currency_code'));
        final focusIndexes = await _tableIndexes(upgraded, 'focus_sessions');
        expect(focusIndexes, contains('focus_single_active'));
      } finally {
        await upgraded.close();
        await directory.delete(recursive: true);
      }
    },
  );
}

Future<void> _simulateVersionOneSchema(AppDatabase database) async {
  await database.customStatement('PRAGMA foreign_keys = OFF');
  for (final table in _postVersionOneTables) {
    await database.customStatement('DROP TABLE IF EXISTS $table');
  }

  await database.customStatement('''
    CREATE TABLE commitments_v1 (
      id TEXT NOT NULL PRIMARY KEY,
      type TEXT NOT NULL,
      title TEXT NOT NULL,
      notes TEXT NULL,
      category_id TEXT NULL,
      parent_id TEXT NULL,
      priority TEXT NOT NULL DEFAULT 'none',
      status TEXT NOT NULL DEFAULT 'active',
      due_date TEXT NULL,
      start_date TEXT NOT NULL,
      end_date TEXT NULL,
      recurrence_type TEXT NOT NULL DEFAULT 'none',
      recurrence_days_mask INTEGER NULL,
      recurrence_times_per_week INTEGER NULL,
      recurrence_interval_days INTEGER NULL,
      target_count INTEGER NOT NULL DEFAULT 1,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''');
  await database.customStatement('''
    INSERT INTO commitments_v1 (
      id, type, title, notes, category_id, parent_id, priority, status,
      due_date, start_date, end_date, recurrence_type, recurrence_days_mask,
      recurrence_times_per_week, recurrence_interval_days, target_count,
      created_at, updated_at
    )
    SELECT
      id, type, title, notes, category_id, parent_id, priority, status,
      due_date, start_date, end_date, recurrence_type, recurrence_days_mask,
      recurrence_times_per_week, recurrence_interval_days, target_count,
      created_at, updated_at
    FROM commitments
  ''');
  await database.customStatement('DROP TABLE commitments');
  await database.customStatement(
    'ALTER TABLE commitments_v1 RENAME TO commitments',
  );
  await database.customStatement(
    'CREATE INDEX commitments_category_id ON commitments (category_id)',
  );
  await database.customStatement(
    'CREATE INDEX commitments_type_status ON commitments (type, status)',
  );
  await database.customStatement('PRAGMA user_version = 1');
}

Future<List<String>> _tableColumns(AppDatabase database, String table) async {
  final rows = await database.customSelect('PRAGMA table_info($table)').get();
  return rows.map((row) => row.read<String>('name')).toList();
}

Future<List<String>> _tableIndexes(AppDatabase database, String table) async {
  final rows = await database.customSelect('PRAGMA index_list($table)').get();
  return rows.map((row) => row.read<String>('name')).toList();
}

class _MigrationClock implements Clock {
  const _MigrationClock(this.instant);
  final DateTime instant;
  @override
  DateTime now() => instant;
}
