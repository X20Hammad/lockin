// The compact schedule label used by habit rows and details.

import 'package:material_ui/material_ui.dart';

import '../../domain/habit_schedule.dart';
import '../../domain/habit_item.dart';

/// Displays the recurrence rule for a habit.
class HabitScheduleLabel extends StatelessWidget {
  /// Creates a schedule label.
  const HabitScheduleLabel({super.key, required this.item});

  /// Habit whose recurrence is shown.
  final HabitItem item;
  @override
  Widget build(BuildContext context) => Text(
    HabitSchedule.label(item.commitment.recurrence),
    style: Theme.of(context).textTheme.bodySmall,
  );
}
