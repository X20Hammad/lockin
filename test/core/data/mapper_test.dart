// Tests complete domain-to-row-to-domain round trips for persisted entities.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/core/data/mappers/category_mapper.dart';
import 'package:lockin/core/data/mappers/commitment_mapper.dart';
import 'package:lockin/core/data/mappers/completion_mapper.dart';
import 'package:lockin/core/database/app_database.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/category.dart';
import 'package:lockin/core/domain/commitment.dart';
import 'package:lockin/core/domain/completion.dart';
import 'package:lockin/core/domain/enums.dart';
import 'package:lockin/core/domain/recurrence.dart';

void main() {
  late AppDatabase database;
  setUp(() async {
    database = AppDatabase.forExecutor(NativeDatabase.memory());
    await database.customSelect('SELECT 1').get();
  });
  tearDown(() async => database.close());

  test(
    'category mapper round trips populated and nullable icon fields',
    () async {
      final populated = Category(
        id: 'c1',
        name: 'Health',
        colorValue: 0xff123456,
        iconKey: 'heart',
        sortOrder: 4,
        createdAt: DateTime.utc(2024, 3, 4),
      );
      await database
          .into(database.categories)
          .insert(CategoryMapper.toCompanion(populated));
      final row = (await database.select(database.categories).get()).single;
      expect(CategoryMapper.fromRow(row), populated);
      final nullable = populated.copyWith(
        id: 'c2',
        name: 'Other',
        clearIconKey: true,
      );
      await database
          .into(database.categories)
          .insert(CategoryMapper.toCompanion(nullable));
      final other = await (database.select(
        database.categories,
      )..where((row) => row.id.equals('c2'))).getSingle();
      expect(CategoryMapper.fromRow(other), nullable);
    },
  );

  test('commitment mapper round trips all fields and nullables', () async {
    await database
        .into(database.categories)
        .insert(
          CategoryMapper.toCompanion(
            Category(
              id: 'c',
              name: 'Group',
              colorValue: 0,
              createdAt: DateTime.utc(2024),
            ),
          ),
        );
    await database
        .into(database.commitments)
        .insert(
          CommitmentsCompanion.insert(
            id: 'p0',
            type: CommitmentType.task,
            title: 'Parent',
            startDate: '2024-01-01',
            createdAt: DateTime.utc(2024),
            updatedAt: DateTime.utc(2024),
          ),
        );
    final populated = Commitment(
      id: 'p',
      type: CommitmentType.habit,
      title: 'Move',
      notes: 'Daily',
      categoryId: 'c',
      parentId: 'p0',
      priority: Priority.high,
      status: CommitmentStatus.archived,
      dueDate: CalendarDate(2024, 2, 29),
      startDate: CalendarDate(2024, 1, 1),
      endDate: CalendarDate(2024, 12, 31),
      recurrence: Recurrence.onWeekdays({1, 3, 7}),
      targetCount: 8,
      createdAt: DateTime.utc(2024, 1, 1),
      updatedAt: DateTime.utc(2024, 2, 1),
    );
    await database
        .into(database.commitments)
        .insert(CommitmentMapper.toCompanion(populated));
    final row = await (database.select(
      database.commitments,
    )..where((row) => row.id.equals('p'))).getSingle();
    expect(CommitmentMapper.fromRow(row), populated);

    final nullable = populated.copyWith(
      id: 'n',
      notes: null,
      clearNotes: true,
      categoryId: null,
      clearCategoryId: true,
      parentId: null,
      clearParentId: true,
      dueDate: null,
      clearDueDate: true,
      endDate: null,
      clearEndDate: true,
      recurrence: Recurrence.everyNDays(5),
    );
    await database
        .into(database.commitments)
        .insert(CommitmentMapper.toCompanion(nullable));
    final other = await (database.select(
      database.commitments,
    )..where((row) => row.id.equals('n'))).getSingle();
    expect(CommitmentMapper.fromRow(other), nullable);
  });

  test('completion mapper round trips populated and null note', () async {
    await database
        .into(database.commitments)
        .insert(
          CommitmentsCompanion.insert(
            id: 'owner',
            type: CommitmentType.task,
            title: 'Task',
            startDate: '2024-01-01',
            createdAt: DateTime.utc(2024),
            updatedAt: DateTime.utc(2024),
          ),
        );
    final populated = Completion(
      id: 'x',
      commitmentId: 'owner',
      date: CalendarDate(2024, 3, 5),
      status: CompletionStatus.skipped,
      count: 2,
      note: 'Later',
      completedAt: DateTime.utc(2024, 3, 5, 12),
    );
    await database
        .into(database.completions)
        .insert(CompletionMapper.toCompanion(populated));
    final row = (await database.select(database.completions).get()).single;
    expect(CompletionMapper.fromRow(row), populated);
    final nullable = populated.copyWith(id: 'y', note: null, clearNote: true);
    await (database.update(database.completions)
          ..where((row) => row.commitmentId.equals('owner')))
        .write(CompletionMapper.toCompanion(nullable));
    final other = await (database.select(
      database.completions,
    )..where((row) => row.id.equals('y'))).getSingle();
    expect(CompletionMapper.fromRow(other), nullable);
  });
}
