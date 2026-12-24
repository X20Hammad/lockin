// Flat Quiet Ledger task row with completion, metadata, and task actions.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/application/interaction_preferences.dart';
import '../../../../core/domain/calendar_date.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../../../core/utils/date_labels.dart';
import '../../../../core/widgets/lockin_motion.dart';
import '../../domain/task_item.dart';

/// Flat task row with separate completion, edit, focus, and swipe actions.
class TaskTile extends ConsumerWidget {
  /// Creates a task tile.
  const TaskTile({
    super.key,
    required this.item,
    required this.today,
    required this.onToggle,
    required this.onOpen,
    required this.onDelete,
    required this.onFocus,
  });

  /// Task data.
  final TaskItem item;

  /// Current day.
  final CalendarDate today;

  /// Completion toggle callback.
  final ValueChanged<bool> onToggle;

  /// Edit callback.
  final VoidCallback onOpen;

  /// Delete callback.
  final VoidCallback onDelete;

  /// Opens a focus session with this task selected.
  final VoidCallback onFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final completed = item.isCompleted;
    final due = item.commitment.dueDate;
    final overdue = item.isOverdue(today);
    final category = item.category;
    final notes = item.commitment.notes;
    final priority = item.commitment.priority;
    final (priorityIcon, priorityColor, priorityLabel) = switch (priority) {
      Priority.none => (null, null, null),
      Priority.low => (
        Icons.flag_outlined,
        colors.inkSecondary,
        'Low priority',
      ),
      Priority.medium => (
        Icons.flag_outlined,
        colors.warning,
        'Medium priority',
      ),
      Priority.high => (Icons.flag_outlined, colors.danger, 'High priority'),
    };

    final metadata = <Widget>[
      if (due != null)
        Text(
          dateLabel(due, today),
          style: typography.bodyS.copyWith(
            color: overdue ? colors.danger : colors.inkSecondary,
          ),
        ),
      if (category != null)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: Color(category.colorValue),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: LockinSpacing.space1),
            Flexible(
              child: Text(
                category.name,
                style: typography.bodyS.copyWith(color: colors.inkSecondary),
              ),
            ),
          ],
        ),
      if (priorityIcon != null && priorityLabel != null)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              priorityIcon,
              size: LockinDimensions.iconInline,
              color: priorityColor,
            ),
            const SizedBox(width: LockinSpacing.space1),
            Flexible(
              child: Text(
                priorityLabel,
                style: typography.bodyS.copyWith(color: colors.inkSecondary),
              ),
            ),
          ],
        ),
      if (overdue)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: LockinDimensions.iconInline,
              color: colors.danger,
              semanticLabel: 'Overdue',
            ),
            const SizedBox(width: LockinSpacing.space1),
            Flexible(
              child: Text(
                'Overdue',
                style: typography.bodyS.copyWith(color: colors.danger),
              ),
            ),
          ],
        ),
    ];

    return Dismissible(
      key: ValueKey(item.commitment.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
        onDelete();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        color: colors.dangerTint,
        padding: const EdgeInsets.only(right: LockinSpacing.space6),
        child: Icon(Icons.delete_outline, color: colors.danger),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: LockinDimensions.taskRowMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: LockinSpacing.space2,
              ),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: LockinDimensions.touchTarget,
                    child: Checkbox(
                      value: completed,
                      semanticLabel: completed
                          ? 'Mark ${item.commitment.title} open'
                          : 'Complete ${item.commitment.title}',
                      onChanged: (value) {
                        final next = value ?? false;
                        lockinHaptic(enabled: haptics, success: next);
                        onToggle(next);
                      },
                    ),
                  ),
                  const SizedBox(width: LockinSpacing.space1),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.light,
                        );
                        onOpen();
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: lockinAnimationDuration(
                              context,
                              const Duration(milliseconds: 120),
                            ),
                            curve: Curves.easeInOutCubic,
                            style: typography.bodyL.copyWith(
                              color: completed
                                  ? colors.inkSecondary
                                  : colors.ink,
                              decoration: completed
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              decorationColor: colors.inkSecondary,
                            ),
                            child: Text(item.commitment.title),
                          ),
                          if (metadata.isNotEmpty) ...[
                            const SizedBox(height: LockinSpacing.space1),
                            Wrap(
                              spacing: LockinSpacing.space2,
                              runSpacing: LockinSpacing.space1,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: metadata,
                            ),
                          ],
                          if (notes != null && notes.isNotEmpty) ...[
                            const SizedBox(height: LockinSpacing.space1),
                            Text(
                              notes,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: typography.bodyS.copyWith(
                                color: colors.inkSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (!completed)
                    IconButton(
                      tooltip: 'Focus on ${item.commitment.title}',
                      onPressed: () {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.light,
                        );
                        onFocus();
                      },
                      iconSize: LockinDimensions.iconControl,
                      icon: const Icon(Icons.center_focus_strong),
                    ),
                ],
              ),
            ),
          ),
          Divider(
            height: LockinSpacing.hairline,
            thickness: LockinSpacing.hairline,
            color: colors.border,
            indent: LockinDimensions.touchTarget + LockinSpacing.space1,
          ),
        ],
      ),
    );
  }
}
