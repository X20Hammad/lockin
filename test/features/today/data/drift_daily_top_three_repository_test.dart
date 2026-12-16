// Tests date-scoped Top 3 persistence and its three-task limit.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/core/database/app_database.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/domain/exceptions.dart';
import 'package:lockin/features/tasks/data/drift_task_repository.dart';
import 'package:lockin/features/today/data/drift_daily_top_three_repository.dart';

void main() {
  late AppDatabase database;
  late DriftTaskRepository tasks;
  late DriftDailyTopThreeRepository topThree;
  final date = CalendarDate(2026, 12, 16);

  setUp(() async {
    database = AppDatabase.forExecutor(NativeDatabase.memory());
    final clock = _FixedClock(DateTime.utc(2026, 12, 16));
    tasks = DriftTaskRepository(database, clock);
    topThree = DriftDailyTopThreeRepository(database);
    await database.customSelect('SELECT 1').get();
  });

  tearDown(() => database.close());

  test('stores up to three unique tasks for each date', () async {
    final selected = [
      await tasks.create(title: 'One'),
      await tasks.create(title: 'Two'),
      await tasks.create(title: 'Three'),
      await tasks.create(title: 'Four'),
    ];
    for (final task in selected.take(3)) {
      await topThree.addTask(date, task.id);
    }
    await expectLater(
      topThree.addTask(date, selected.last.id),
      throwsA(isA<ValidationException>()),
    );
    expect((await topThree.getForDate(date)).map((item) => item.position), [
      1,
      2,
      3,
    ]);
    await topThree.addTask(date.addDays(1), selected.last.id);
    expect(await topThree.getForDate(date.addDays(1)), hasLength(1));
  });
}

class _FixedClock implements Clock {
  const _FixedClock(this.instant);
  final DateTime instant;
  @override
  DateTime now() => instant;
}
