// Immutable task-or-habit entity and pure scheduling logic.

import 'calendar_date.dart';
import 'enums.dart';
import 'recurrence.dart';

/// Shared domain entity for tasks and habits.
final class Commitment {
  /// Creates a commitment.
  const Commitment({
    required this.id,
    required this.type,
    required this.title,
    this.notes,
    this.categoryId,
    this.parentId,
    this.priority = Priority.none,
    this.status = CommitmentStatus.active,
    this.dueDate,
    this.plannedStartMinutes,
    this.plannedDurationMinutes,
    required this.startDate,
    this.endDate,
    required this.recurrence,
    this.targetCount = 1,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Stable UUID.
  final String id;

  /// Task or habit kind.
  final CommitmentType type;

  /// User-visible title.
  final String title;

  /// Optional notes.
  final String? notes;

  /// Optional category UUID.
  final String? categoryId;

  /// Optional parent commitment UUID.
  final String? parentId;

  /// Importance.
  final Priority priority;

  /// Active or archived state.
  final CommitmentStatus status;

  /// Optional one-off task due day.
  final CalendarDate? dueDate;

  /// Optional scheduled start in minutes from midnight.
  final int? plannedStartMinutes;

  /// Optional planned duration in minutes.
  final int? plannedDurationMinutes;

  /// First applicable day.
  final CalendarDate startDate;

  /// Optional final applicable day.
  final CalendarDate? endDate;

  /// Recurrence configuration.
  final Recurrence recurrence;

  /// Required completion count for a fully completed day.
  final int targetCount;

  /// Creation instant in UTC.
  final DateTime createdAt;

  /// Last update instant in UTC.
  final DateTime updatedAt;

  /// Returns whether this commitment applies and is active on [date].
  bool isActiveOn(CalendarDate date) =>
      status == CommitmentStatus.active &&
      date >= startDate &&
      (endDate == null || date <= endDate!);

  /// Returns whether the recurrence makes this commitment eligible on [date].
  bool isDueOn(CalendarDate date) {
    if (!isActiveOn(date)) return false;
    return switch (recurrence.type) {
      RecurrenceType.none => false,
      RecurrenceType.daily || RecurrenceType.timesPerWeek => true,
      RecurrenceType.weekdays => recurrence.daysOfWeek.contains(date.weekday),
      RecurrenceType.everyNDays =>
        startDate.daysBetween(date) % recurrence.intervalDays! == 0,
    };
  }

  /// Copies this commitment with selected fields replaced.
  Commitment copyWith({
    String? id,
    CommitmentType? type,
    String? title,
    String? notes,
    bool clearNotes = false,
    String? categoryId,
    bool clearCategoryId = false,
    String? parentId,
    bool clearParentId = false,
    Priority? priority,
    CommitmentStatus? status,
    CalendarDate? dueDate,
    bool clearDueDate = false,
    int? plannedStartMinutes,
    bool clearPlannedStart = false,
    int? plannedDurationMinutes,
    bool clearPlannedDuration = false,
    CalendarDate? startDate,
    CalendarDate? endDate,
    bool clearEndDate = false,
    Recurrence? recurrence,
    int? targetCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Commitment(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    notes: clearNotes ? null : notes ?? this.notes,
    categoryId: clearCategoryId ? null : categoryId ?? this.categoryId,
    parentId: clearParentId ? null : parentId ?? this.parentId,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
    plannedStartMinutes: clearPlannedStart
        ? null
        : plannedStartMinutes ?? this.plannedStartMinutes,
    plannedDurationMinutes: clearPlannedDuration
        ? null
        : plannedDurationMinutes ?? this.plannedDurationMinutes,
    startDate: startDate ?? this.startDate,
    endDate: clearEndDate ? null : endDate ?? this.endDate,
    recurrence: recurrence ?? this.recurrence,
    targetCount: targetCount ?? this.targetCount,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Commitment &&
      id == other.id &&
      type == other.type &&
      title == other.title &&
      notes == other.notes &&
      categoryId == other.categoryId &&
      parentId == other.parentId &&
      priority == other.priority &&
      status == other.status &&
      dueDate == other.dueDate &&
      startDate == other.startDate &&
      endDate == other.endDate &&
      recurrence == other.recurrence &&
      targetCount == other.targetCount &&
      createdAt == other.createdAt &&
      updatedAt == other.updatedAt;
  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    notes,
    categoryId,
    parentId,
    priority,
    status,
    dueDate,
    startDate,
    endDate,
    recurrence,
    targetCount,
    createdAt,
    updatedAt,
  );
  @override
  String toString() =>
      'Commitment(id: $id, type: $type, title: $title, status: $status, startDate: $startDate)';
}
