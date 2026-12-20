// Drift schema for shared task and habit commitments.

import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import 'categories.dart';

/// Shared task and habit table.
@DataClassName('CommitmentRow')
class Commitments extends Table {
  @override
  String get tableName => 'commitments';
  TextColumn get id => text()();
  TextColumn get type => textEnum<CommitmentType>()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get notes => text().nullable()();
  TextColumn get categoryId => text().nullable().references(
    Categories,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get parentId => text().nullable().references(
    Commitments,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get priority =>
      textEnum<Priority>().withDefault(const Constant('none'))();
  TextColumn get status =>
      textEnum<CommitmentStatus>().withDefault(const Constant('active'))();
  TextColumn get dueDate => text().nullable()();
  IntColumn get plannedStartMinutes => integer().nullable().check(
    const CustomExpression<bool>(
      'planned_start_minutes IS NULL OR (planned_start_minutes >= 0 AND planned_start_minutes < 1440)',
    ),
  )();
  IntColumn get plannedDurationMinutes => integer().nullable().check(
    const CustomExpression<bool>(
      'planned_duration_minutes IS NULL OR planned_duration_minutes > 0',
    ),
  )();
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  TextColumn get recurrenceType =>
      textEnum<RecurrenceType>().withDefault(const Constant('none'))();
  IntColumn get recurrenceDaysMask => integer().nullable()();
  IntColumn get recurrenceTimesPerWeek => integer().nullable().check(
    const CustomExpression<bool>('recurrence_times_per_week BETWEEN 1 AND 7'),
  )();
  IntColumn get recurrenceIntervalDays => integer().nullable().check(
    const CustomExpression<bool>('recurrence_interval_days >= 2'),
  )();
  IntColumn get targetCount => integer()
      .withDefault(const Constant(1))
      .check(const CustomExpression<bool>('target_count >= 1'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<String> get customConstraints => [
    'CHECK (length(title) BETWEEN 1 AND 120)',
    'CHECK (recurrence_times_per_week IS NULL OR recurrence_times_per_week BETWEEN 1 AND 7)',
    'CHECK (recurrence_interval_days IS NULL OR recurrence_interval_days >= 2)',
    'CHECK (target_count >= 1)',
  ];

  @override
  Set<Column<Object>> get primaryKey => {id};
  @override
  List<Set<Column<Object>>> get uniqueKeys => [];
}
