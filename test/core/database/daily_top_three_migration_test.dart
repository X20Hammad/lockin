// Verifies the Top 3 schema upgrade leaves earlier commitment data intact.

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

void main() {
  test('version 1 data remains after adding the Top 3 table', () async {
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
    final completionRepository = DriftCompletionRepository(oldDatabase, clock);
    await completionRepository.record(
      commitmentId: task.id,
      date: CalendarDate(2026, 12, 16),
      status: CompletionStatus.done,
    );

    // Simulate the Module 2 schema: all existing tables and rows, no new table.
    await oldDatabase.customStatement('DROP TABLE daily_top_three');
    await oldDatabase.customStatement('PRAGMA user_version = 1');
    await oldDatabase.close();

    final upgraded = AppDatabase.forExecutor(NativeDatabase(file));
    await upgraded.customSelect('SELECT 1').get();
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
    await upgraded.close();
    await directory.delete(recursive: true);
  });
}

class _MigrationClock implements Clock {
  const _MigrationClock(this.instant);
  final DateTime instant;
  @override
  DateTime now() => instant;
}
