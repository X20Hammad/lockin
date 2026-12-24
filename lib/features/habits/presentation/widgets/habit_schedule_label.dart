// The compact schedule label used by habit rows and details.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../domain/habit_schedule.dart';
import '../../domain/habit_item.dart';

/// Displays the recurrence rule for a habit.
class HabitScheduleLabel extends StatelessWidget {
  /// Creates a schedule label.
  const HabitScheduleLabel({super.key, required this.item});

  /// Habit whose recurrence is shown.
  final HabitItem item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Text(
      HabitSchedule.label(item.commitment.recurrence),
      style: typography.bodyS.copyWith(color: colors.inkSecondary),
    );
  }
}
