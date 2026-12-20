// Habit row with its schedule, category, streak, and completion counter.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/today_provider.dart';
import '../../application/habits_providers.dart';
import '../../application/habit_streak_controller.dart';
import '../../domain/habit_item.dart';
import '../../../../core/application/interaction_preferences.dart';
import '../../../../core/widgets/lockin_motion.dart';
import 'habit_completion_button.dart';
import 'habit_schedule_label.dart';
import 'habit_streak_badge.dart';

/// List tile for a recurring habit.
class HabitTile extends ConsumerWidget {
  /// Creates a habit tile.
  const HabitTile({super.key, required this.item});

  /// Habit data.
  final HabitItem item;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final streak = ref.watch(
      habitStreakProvider((id: item.commitment.id, today: today)),
    );
    final count = item.countOn(today);
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacing16,
        vertical: AppConstants.spacing4,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => context.push('/habits/${item.commitment.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.commitment.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    HabitScheduleLabel(item: item),
                    Wrap(
                      spacing: 4,
                      children: [
                        HabitStreakBadge(count: streak.current),
                        if (item.category != null)
                          Chip(
                            avatar: CircleAvatar(
                              backgroundColor: Color(item.category!.colorValue),
                              radius: 5,
                            ),
                            label: Text(item.category!.name),
                          ),
                      ],
                    ),
                    if (item.commitment.targetCount > 1)
                      Text(
                        'Progress: $count of ${item.commitment.targetCount}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ),
            HabitCompletionButton(
              count: count,
              target: item.commitment.targetCount,
              onChanged: (value) async {
                lockinHaptic(
                  enabled: haptics,
                  success: value >= item.commitment.targetCount,
                );
                try {
                  await ref
                      .read(habitStreakControllerProvider)
                      .setCount(item.commitment.id, today, value);
                } on Exception {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not update this habit.'),
                      ),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
