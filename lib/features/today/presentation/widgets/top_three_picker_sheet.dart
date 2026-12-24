// Quiet Ledger sheet for selecting tasks to add to today's Top 3.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/application/interaction_preferences.dart';
import '../../../../core/domain/calendar_date.dart';
import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../../../core/utils/date_labels.dart';
import '../../../../core/widgets/lockin_motion.dart';
import '../../../tasks/domain/task_item.dart';
import '../../application/today_providers.dart';

/// Bottom sheet for adding active tasks to today's Top 3.
class TopThreePickerSheet extends ConsumerWidget {
  /// Creates a picker scoped to [date].
  const TopThreePickerSheet({
    super.key,
    required this.date,
    required this.selectedIds,
  });

  /// Local day receiving selections.
  final CalendarDate date;

  /// IDs already occupying slots.
  final Set<String> selectedIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .65,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                LockinSpacing.space5,
                LockinSpacing.space5,
                LockinSpacing.space5,
                LockinSpacing.space3,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  'Choose a task',
                  style: typography.titleL.copyWith(color: colors.ink),
                ),
              ),
            ),
            Expanded(
              child: ref
                  .watch(allActiveTaskItemsProvider)
                  .when(
                    loading: () => const _PickerSkeleton(),
                    error: (_, _) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: LockinSpacing.space5,
                      ),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tasks are unavailable.',
                              style: typography.bodyM.copyWith(
                                color: colors.ink,
                              ),
                            ),
                            const SizedBox(height: LockinSpacing.space1),
                            Text(
                              'Try again. Your data is stored on this device.',
                              style: typography.bodyS.copyWith(
                                color: colors.inkSecondary,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                lockinHaptic(
                                  enabled: haptics,
                                  kind: LockinHapticKind.selection,
                                );
                                ref.invalidate(allActiveTaskItemsProvider);
                              },
                              icon: const Icon(
                                Icons.refresh,
                                size: LockinDimensions.iconControl,
                              ),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    data: (items) {
                      final choices = items
                          .where(
                            (item) => !selectedIds.contains(item.commitment.id),
                          )
                          .toList(growable: false);
                      if (choices.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: LockinSpacing.space5,
                          ),
                          child: Text(
                            'No other active tasks available.',
                            style: typography.bodyM.copyWith(
                              color: colors.inkSecondary,
                            ),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: choices.length,
                        separatorBuilder: (context, index) => Divider(
                          height: LockinSpacing.hairline,
                          thickness: LockinSpacing.hairline,
                          color: colors.border,
                          indent: LockinSpacing.space5,
                          endIndent: LockinSpacing.space5,
                        ),
                        itemBuilder: (context, index) {
                          final item = choices[index];
                          return InkWell(
                            onTap: () {
                              lockinHaptic(
                                enabled: haptics,
                                kind: LockinHapticKind.selection,
                              );
                              _addTask(context, ref, item);
                            },
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: LockinDimensions.taskRowMinHeight,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: LockinSpacing.space5,
                                  vertical: LockinSpacing.space2,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.commitment.title,
                                            style: typography.bodyL.copyWith(
                                              color: colors.ink,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: LockinSpacing.space1,
                                          ),
                                          Text(
                                            item.commitment.dueDate == null
                                                ? 'No due date'
                                                : dateLabel(
                                                    item.commitment.dueDate!,
                                                    date,
                                                  ),
                                            style: typography.bodyS.copyWith(
                                              color: colors.inkSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: LockinSpacing.space2),
                                    Icon(
                                      Icons.add,
                                      size: LockinDimensions.iconControl,
                                      color: colors.inkSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addTask(
    BuildContext context,
    WidgetRef ref,
    TaskItem item,
  ) async {
    try {
      await ref
          .read(dailyTopThreeRepositoryProvider)
          .addTask(date, item.commitment.id);
      if (context.mounted) Navigator.pop(context);
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not add this task to the Top 3.'),
          ),
        );
      }
    }
  }
}

class _PickerSkeleton extends StatelessWidget {
  const _PickerSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.symmetric(horizontal: LockinSpacing.space5),
    children: [
      for (var index = 0; index < 3; index++)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: LockinSpacing.space4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LockinSkeleton(height: 16, width: 180),
              SizedBox(height: LockinSpacing.space2),
              LockinSkeleton(height: 12, width: 110),
            ],
          ),
        ),
    ],
  );
}
