// Quiet Ledger habit row with schedule, metadata, streak, and completion stepper.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/application/interaction_preferences.dart';
import '../../../../core/providers/today_provider.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../../../core/widgets/lockin_motion.dart';
import '../../application/habit_streak_controller.dart';
import '../../application/habits_providers.dart';
import '../../domain/habit_item.dart';
import 'habit_completion_button.dart';
import 'habit_schedule_label.dart';
import 'habit_streak_badge.dart';

/// Flat habit row with a trailing repetition stepper and details navigation.
class HabitTile extends ConsumerWidget {
  /// Creates a habit tile.
  const HabitTile({super.key, required this.item});

  /// Habit data.
  final HabitItem item;

  void _open(BuildContext context, WidgetRef ref) {
    final haptics = ref.read(interactionPreferencesProvider).hapticsEnabled;
    lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
    context.push(RoutePaths.habitEditPath(item.commitment.id));
  }

  Future<void> _changed(BuildContext context, WidgetRef ref, int value) async {
    final haptics = ref.read(interactionPreferencesProvider).hapticsEnabled;
    lockinHaptic(
      enabled: haptics,
      success: value >= item.commitment.targetCount,
    );
    try {
      await ref
          .read(habitStreakControllerProvider)
          .setCount(item.commitment.id, ref.read(todayProvider), value);
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update this habit.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final today = ref.watch(todayProvider);
    final streak = ref.watch(
      habitStreakProvider((id: item.commitment.id, today: today)),
    );
    final count = item.countOn(today);
    final target = item.commitment.targetCount;
    final stepper = HabitCompletionButton(
      count: count,
      target: target,
      onChanged: (value) => _changed(context, ref, value),
    );
    final metadata = Wrap(
      spacing: LockinSpacing.space2,
      runSpacing: LockinSpacing.space1,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        HabitScheduleLabel(item: item),
        if (item.category != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: Color(item.category!.colorValue),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: LockinSpacing.space1),
              Text(
                item.category!.name,
                style: typography.bodyS.copyWith(color: colors.inkSecondary),
              ),
            ],
          ),
        HabitStreakBadge(count: streak.current),
        if (target > 1)
          Text(
            '$count of $target',
            style: typography.bodyS.copyWith(color: colors.inkSecondary),
          ),
      ],
    );
    final info = InkWell(
      onTap: () => _open(context, ref),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: LockinDimensions.touchTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.commitment.title,
                style: typography.bodyL.copyWith(color: colors.ink),
              ),
              const SizedBox(height: LockinSpacing.space1),
              metadata,
            ],
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LockinDimensions.habitRowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stackTrailing =
                    constraints.maxWidth < 300 ||
                    MediaQuery.textScalerOf(context).scale(1) > 1.4;
                if (stackTrailing) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      info,
                      Align(alignment: Alignment.centerRight, child: stepper),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: info),
                    const SizedBox(width: LockinSpacing.space2),
                    stepper,
                  ],
                );
              },
            ),
          ),
        ),
        Divider(
          height: LockinSpacing.hairline,
          thickness: LockinSpacing.hairline,
          color: colors.border,
        ),
      ],
    );
  }
}
