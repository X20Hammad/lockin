// Converts commitment Drift rows to and from domain entities.

import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../../domain/calendar_date.dart';
import '../../domain/commitment.dart';
import '../../domain/enums.dart';
import '../../domain/recurrence.dart';

/// Maps commitment persistence objects and domain values.
final class CommitmentMapper {
  /// Converts a database row to a domain commitment.
  static Commitment fromRow(CommitmentRow row) => Commitment(
    id: row.id,
    type: row.type,
    title: row.title,
    notes: row.notes,
    categoryId: row.categoryId,
    parentId: row.parentId,
    priority: row.priority,
    status: row.status,
    dueDate: row.dueDate == null ? null : CalendarDate.parse(row.dueDate!),
    plannedStartMinutes: row.plannedStartMinutes,
    plannedDurationMinutes: row.plannedDurationMinutes,
    startDate: CalendarDate.parse(row.startDate),
    endDate: row.endDate == null ? null : CalendarDate.parse(row.endDate!),
    recurrence: switch (row.recurrenceType) {
      RecurrenceType.none => Recurrence.none(),
      RecurrenceType.daily => Recurrence.daily(),
      RecurrenceType.weekdays => Recurrence.onWeekdays(
        Recurrence.weekdaysFromMask(row.recurrenceDaysMask ?? 0),
      ),
      RecurrenceType.timesPerWeek => Recurrence.timesPerWeek(
        row.recurrenceTimesPerWeek!,
      ),
      RecurrenceType.everyNDays => Recurrence.everyNDays(
        row.recurrenceIntervalDays!,
      ),
    },
    targetCount: row.targetCount,
    createdAt: row.createdAt.toUtc(),
    updatedAt: row.updatedAt.toUtc(),
  );

  /// Converts a domain commitment to an insert/update companion.
  static CommitmentsCompanion toCompanion(Commitment value) =>
      CommitmentsCompanion.insert(
        id: value.id,
        type: value.type,
        title: value.title,
        notes: Value(value.notes),
        categoryId: Value(value.categoryId),
        parentId: Value(value.parentId),
        priority: Value(value.priority),
        status: Value(value.status),
        dueDate: Value(value.dueDate?.format()),
        plannedStartMinutes: Value(value.plannedStartMinutes),
        plannedDurationMinutes: Value(value.plannedDurationMinutes),
        startDate: value.startDate.format(),
        endDate: Value(value.endDate?.format()),
        recurrenceType: Value(value.recurrence.type),
        recurrenceDaysMask: Value(value.recurrence.daysMask),
        recurrenceTimesPerWeek: Value(value.recurrence.timesPerWeek),
        recurrenceIntervalDays: Value(value.recurrence.intervalDays),
        targetCount: Value(value.targetCount),
        createdAt: value.createdAt.toUtc(),
        updatedAt: value.updatedAt.toUtc(),
      );
}
