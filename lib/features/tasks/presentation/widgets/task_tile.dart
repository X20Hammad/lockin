// Task row with completion, category, due date, priority, and notes.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/calendar_date.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_labels.dart';
import '../../domain/task_item.dart';
import '../../../../../core/application/interaction_preferences.dart';
import '../../../../../core/widgets/lockin_motion.dart';

/// Task row with separate completion and edit tap targets.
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
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final completed = item.isCompleted;
    final due = item.commitment.dueDate;
    final theme = Theme.of(context);
    final darkTheme = theme.brightness == Brightness.dark;
    final priority = item.commitment.priority;
    final (icon, color, label) = switch (priority) {
      Priority.none => (null, null, null),
      Priority.low => (
        Icons.flag_outlined,
        darkTheme ? AppColors.darkPriorityLow : AppColors.priorityLow,
        'Low priority',
      ),
      Priority.medium => (
        Icons.flag,
        darkTheme ? AppColors.darkPriorityMedium : AppColors.priorityMedium,
        'Medium priority',
      ),
      Priority.high => (
        Icons.priority_high,
        darkTheme ? AppColors.darkPriorityHigh : AppColors.priorityHigh,
        'High priority',
      ),
    };
    return Dismissible(
      key: ValueKey(item.commitment.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        color: theme.colorScheme.errorContainer,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacing16,
          vertical: AppConstants.spacing4,
        ),
        child: Row(
          children: [
            const SizedBox(width: AppConstants.spacing8),
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              width: 3,
              height: 42,
              decoration: BoxDecoration(
                color: completed
                    ? theme.colorScheme.outlineVariant
                    : item.isOverdue(today)
                    ? theme.colorScheme.error
                    : color ??
                          theme.colorScheme.primary.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(AppConstants.radius8),
              ),
            ),
            const SizedBox(width: AppConstants.spacing4),
            Semantics(
              label: completed
                  ? 'Mark ${item.commitment.title} open'
                  : 'Complete ${item.commitment.title}',
              button: true,
              child: SizedBox(
                width: 56,
                height: 56,
                child: Checkbox(
                  value: completed,
                  onChanged: (value) {
                    lockinHaptic(enabled: haptics, success: value ?? false);
                    onToggle(value ?? false);
                  },
                ),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: onOpen,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.commitment.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          decoration: completed
                              ? TextDecoration.lineThrough
                              : null,
                          color: completed
                              ? theme.colorScheme.onSurfaceVariant
                              : null,
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (due != null)
                            Text(
                              dateLabel(due, today),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: item.isOverdue(today)
                                    ? theme.colorScheme.error
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          if (item.category case final category?)
                            Chip(
                              avatar: CircleAvatar(
                                backgroundColor: Color(category.colorValue),
                                radius: 5,
                              ),
                              label: Text(category.name),
                              visualDensity: VisualDensity.compact,
                            ),
                          if (icon != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(icon, size: 16, color: color),
                                const SizedBox(width: 3),
                                Text(label!, style: theme.textTheme.labelSmall),
                              ],
                            ),
                        ],
                      ),
                      if (item.commitment.notes case final notes?
                          when notes.isNotEmpty)
                        Text(
                          notes,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (!completed)
              IconButton(
                tooltip: 'Focus on ${item.commitment.title}',
                onPressed: onFocus,
                icon: const Icon(Icons.center_focus_strong),
              ),
          ],
        ),
      ),
    );
  }
}
