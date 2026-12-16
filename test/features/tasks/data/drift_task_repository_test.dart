// Tests task query filtering, sorting, completion, and reactive joins.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/core/data/repositories/drift_category_repository.dart';
import 'package:lockin/core/database/app_database.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/category.dart';
import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/domain/enums.dart';
import 'package:lockin/core/domain/exceptions.dart';
import 'package:lockin/features/tasks/data/drift_task_repository.dart';
import 'package:lockin/features/tasks/domain/task_query.dart';

void main() {
  late AppDatabase db;
  late _FakeClock clock;
  late DriftTaskRepository tasks;
  late DriftCategoryRepository categories;
  setUp(() async {
    db = AppDatabase.forExecutor(NativeDatabase.memory());
    clock = _FakeClock(DateTime.utc(2025, 1, 10));
    tasks = DriftTaskRepository(db, clock);
    categories = DriftCategoryRepository(db, clock);
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() async => db.close());

  test('create trims text and sets one-off defaults', () async {
    final item = await tasks.create(
      title: '  Plan  ',
      notes: '  ',
      dueDate: CalendarDate(2025, 1, 10),
    );
    expect(item.title, 'Plan');
    expect(item.notes, isNull);
    expect(item.type, CommitmentType.task);
    expect(item.recurrence.type, RecurrenceType.none);
    expect(item.startDate, CalendarDate(2025, 1, 10));
    expect(item.targetCount, 1);
    expect(item.status, CommitmentStatus.active);
    await expectLater(
      tasks.create(title: '   '),
      throwsA(isA<ValidationException>()),
    );
  });

  test(
    'filters categories, completion states, and sorts null dates last',
    () async {
      final category = await categories.create(
        Category(
          id: '',
          name: 'Work',
          colorValue: 0xff123456,
          createdAt: clock.now(),
        ),
      );
      final late = await tasks.create(
        title: 'Later',
        dueDate: CalendarDate(2025, 1, 12),
        categoryId: category.id,
        priority: Priority.high,
      );
      clock.instant = DateTime.utc(2025, 1, 11);
      await tasks.create(title: 'Undated');
      clock.instant = DateTime.utc(2025, 1, 12);
      await tasks.create(title: 'Soon', dueDate: CalendarDate(2025, 1, 11));
      expect(
        (await tasks.watchTasks(const TaskQuery()).first).map(
          (e) => e.commitment.title,
        ),
        ['Soon', 'Later', 'Undated'],
      );
      expect(
        (await tasks.watchTasks(TaskQuery(categoryId: category.id)).first)
            .single
            .commitment
            .id,
        late.id,
      );
      await tasks.setCompleted(late.id, true);
      expect(
        (await tasks.watchTasks(const TaskQuery()).first).map(
          (e) => e.commitment.title,
        ),
        ['Soon', 'Undated'],
      );
      expect(
        (await tasks
                .watchTasks(
                  const TaskQuery(
                    completionFilter: TaskCompletionFilter.completed,
                  ),
                )
                .first)
            .single
            .isCompleted,
        isTrue,
      );
      expect(
        (await tasks
                .watchTasks(
                  const TaskQuery(
                    completionFilter: TaskCompletionFilter.all,
                    sort: TaskSort.newest,
                  ),
                )
                .first)
            .first
            .commitment
            .title,
        'Soon',
      );
    },
  );

  test(
    'completion toggle is idempotent and reactivity tracks completion changes',
    () async {
      final task = await tasks.create(title: 'Finish');
      final emissions = expectLater(
        tasks.watchTasks(
          const TaskQuery(completionFilter: TaskCompletionFilter.all),
        ),
        emitsInOrder([
          hasLength(1),
          predicate<List<dynamic>>((items) => items.single.isCompleted),
          hasLength(1),
        ]),
      );
      await tasks.setCompleted(task.id, true);
      await tasks.setCompleted(task.id, true);
      expect(
        (await tasks
                .watchTasks(
                  const TaskQuery(completionFilter: TaskCompletionFilter.all),
                )
                .first)
            .where((item) => item.isCompleted)
            .length,
        1,
      );
      await tasks.setCompleted(task.id, false);
      await emissions;
    },
  );

  test(
    'due-on-or-before includes past and today, excludes future and completed',
    () async {
      final overdue = await tasks.create(
        title: 'Old',
        dueDate: CalendarDate(2025, 1, 9),
      );
      final today = await tasks.create(
        title: 'Today',
        dueDate: CalendarDate(2025, 1, 10),
      );
      await tasks.create(title: 'Tomorrow', dueDate: CalendarDate(2025, 1, 11));
      await tasks.setCompleted(today.id, true);
      expect(
        (await tasks
                .watchOpenTasksDueOnOrBefore(CalendarDate(2025, 1, 10))
                .first)
            .map((e) => e.commitment.id)
            .toSet(),
        {overdue.id},
      );
    },
  );
}

final class _FakeClock implements Clock {
  _FakeClock(this.instant);
  DateTime instant;
  @override
  DateTime now() => instant;
}
