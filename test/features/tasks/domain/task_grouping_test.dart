// Tests due-date task section boundaries and hidden empty sections.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/core/domain/calendar_date.dart';
import 'package:lockin/core/domain/commitment.dart';
import 'package:lockin/core/domain/enums.dart';
import 'package:lockin/core/domain/recurrence.dart';
import 'package:lockin/features/tasks/domain/task_grouping.dart';
import 'package:lockin/features/tasks/domain/task_item.dart';

void main() {
  final today = CalendarDate(2025, 1, 10);
  TaskItem item(String id, CalendarDate? due) => TaskItem(
    commitment: Commitment(
      id: id,
      type: CommitmentType.task,
      title: id,
      dueDate: due,
      startDate: today,
      recurrence: Recurrence.none(),
      createdAt: DateTime.utc(2025),
      updatedAt: DateTime.utc(2025),
    ),
  );
  test('groups overdue, today, upcoming, and undated tasks', () {
    final result = groupTasks([
      item('old', today.addDays(-1)),
      item('today', today),
      item('next', today.addDays(1)),
      item('none', null),
    ], today);
    expect(result.overdue.single.commitment.id, 'old');
    expect(result.today.single.commitment.id, 'today');
    expect(result.upcoming.single.commitment.id, 'next');
    expect(result.noDueDate.single.commitment.id, 'none');
    expect(result.nonEmpty.keys, [
      'Overdue',
      'Today',
      'Upcoming',
      'No due date',
    ]);
  });
  test('hides empty sections and respects boundary day', () {
    final result = groupTasks([item('today', today)], today);
    expect(result.nonEmpty.keys, ['Today']);
  });
}
