// Tests Drift-backed repositories, database constraints, transactions, and cascades.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/core/data/repositories/drift_category_repository.dart';
import 'package:lockin/core/data/repositories/drift_commitment_repository.dart';
import 'package:lockin/core/data/repositories/drift_completion_repository.dart';
import 'package:lockin/core/database/app_database.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/category.dart';
import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/domain/commitment.dart';
import 'package:lockin/core/domain/enums.dart';
import 'package:lockin/core/domain/exceptions.dart';
import 'package:lockin/core/domain/recurrence.dart';
import 'package:lockin/core/domain/repositories/commitment_repository.dart';

void main() {
  late AppDatabase database;
  late _FakeClock clock;
  late DriftCategoryRepository categories;
  late DriftCommitmentRepository commitments;
  late DriftCompletionRepository completions;
  setUp(() async {
    database = AppDatabase.forExecutor(NativeDatabase.memory());
    clock = _FakeClock(DateTime.utc(2025, 1, 1));
    categories = DriftCategoryRepository(database, clock);
    commitments = DriftCommitmentRepository(database, clock);
    completions = DriftCompletionRepository(database, clock);
    await database.customSelect('SELECT 1').get();
  });
  tearDown(() async => database.close());

  Commitment draft({
    String id = 'commitment',
    String title = 'Read',
    String? categoryId,
    String? parentId,
    CommitmentType type = CommitmentType.habit,
    int targetCount = 1,
  }) => Commitment(
    id: id,
    type: type,
    title: title,
    categoryId: categoryId,
    parentId: parentId,
    startDate: CalendarDate(2025, 1, 1),
    recurrence: Recurrence.daily(),
    targetCount: targetCount,
    createdAt: DateTime.utc(2024),
    updatedAt: DateTime.utc(2024),
  );
  Category category(String id, String name) => Category(
    id: id,
    name: name,
    colorValue: 0xff123456,
    iconKey: 'book',
    sortOrder: 1,
    createdAt: DateTime.utc(2024),
  );

  test('category duplicate names and invalid commitment titles become validation errors', () async {
    await categories.create(category('c1', 'Work'));
    await expectLater(
      categories.create(category('c2', 'Work')),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      commitments.create(draft(title: '')),
      throwsA(isA<ValidationException>()),
    );
  });

  test(
    'commitment create, update timestamps, archive, unarchive and delete',
    () async {
      final created = await commitments.create(
        draft(type: CommitmentType.task),
      );
      expect((await commitments.getById(created.id))!.createdAt, clock.value);
      clock.value = DateTime.utc(2025, 1, 2);
      final updated = await commitments.update(
        created.copyWith(title: 'Updated'),
      );
      expect(updated.updatedAt, clock.value);
      await commitments.archive(created.id);
      expect(
        (await commitments.getById(created.id))!.status,
        CommitmentStatus.archived,
      );
      await commitments.unarchive(created.id);
      expect(
        (await commitments.getById(created.id))!.status,
        CommitmentStatus.active,
      );
      await commitments.delete(created.id);
      expect(await commitments.getById(created.id), isNull);
    },
  );

  test('filters by type, status, and category and reacts to inserts', () async {
    final group = await categories.create(category('c', 'Work'));
    await commitments.create(draft(id: 'habit', categoryId: group.id));
    await commitments.create(draft(id: 'task', type: CommitmentType.task));
    final first = commitments.watchAll().first;
    expect((await first).length, 2);
    expect(
      (await commitments
              .watchAll(const CommitmentFilter(type: CommitmentType.task))
              .first)
          .single
          .id,
      'task',
    );
    await commitments.archive('task');
    expect(
      (await commitments
              .watchAll(
                const CommitmentFilter(status: CommitmentStatus.archived),
              )
              .first)
          .single
          .id,
      'task',
    );
    final emissions = expectLater(
      commitments.watchAll(),
      emitsInOrder([hasLength(1), hasLength(2)]),
    );
    await commitments.create(draft(id: 'third'));
    await emissions;
    expect(
      (await commitments
              .watchAll(const CommitmentFilter(categoryId: 'c'))
              .first)
          .single
          .id,
      'habit',
    );
  });

  test('completion upserts a day, supports counts and inclusive ranges, and watches changes', () async {
    await commitments.create(draft(targetCount: 8));
    final date = CalendarDate(2025, 1, 2);
    final changes = expectLater(
      completions.watchForDate(date),
      emitsInOrder([isEmpty, hasLength(1), hasLength(1), isEmpty]),
    );
    final one = await completions.record(
      commitmentId: 'commitment',
      date: date,
      count: 3,
    );
    clock.value = DateTime.utc(2025, 1, 3);
    final two = await completions.record(
      commitmentId: 'commitment',
      date: date,
      count: 8,
      note: 'goal',
    );
    expect(two.id, one.id);
    expect(
      (await completions.getForCommitment(
        'commitment',
        from: date,
        to: date,
      )).single.count,
      8,
    );
    await completions.remove('commitment', date);
    await changes;
  });

  test('foreign key cascade and set-null behavior are enabled', () async {
    final group = await categories.create(category('cat', 'Work'));
    await commitments.create(draft(id: 'parent', categoryId: group.id));
    await commitments.create(
      draft(id: 'child', parentId: 'parent', categoryId: group.id),
    );
    await completions.record(
      commitmentId: 'parent',
      date: CalendarDate(2025, 1, 1),
    );
    await commitments.delete('parent');
    expect(await completions.getForCommitment('parent'), isEmpty);
    expect((await commitments.getById('child'))!.parentId, isNull);
    expect((await commitments.getById('child'))!.categoryId, group.id);
    await categories.delete(group.id);
    expect((await commitments.getById('child'))!.categoryId, isNull);
  });

  test('failed transaction rolls back all writes', () async {
    await expectLater(
      database.transaction(() async {
        await categories.create(category('first', 'First'));
        await categories.create(category('second', 'First'));
      }),
      throwsA(isA<ValidationException>()),
    );
    expect(await categories.getById('first'), isNull);
  });

  test('clearForCommitment removes every dated completion', () async {
    await commitments.create(draft());
    await completions.record(
      commitmentId: 'commitment',
      date: CalendarDate(2025, 1, 1),
    );
    await completions.record(
      commitmentId: 'commitment',
      date: CalendarDate(2025, 1, 2),
    );
    await completions.clearForCommitment('commitment');
    expect(await completions.getForCommitment('commitment'), isEmpty);
  });
}

final class _FakeClock implements Clock {
  _FakeClock(this.value);
  DateTime value;
  @override
  DateTime now() => value;
}
