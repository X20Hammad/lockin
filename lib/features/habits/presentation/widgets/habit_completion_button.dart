// Quiet Ledger repetition stepper for dated habit completions.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';

/// Controls decrement/increment of a habit's existing completion record.
class HabitCompletionButton extends StatelessWidget {
  /// Creates a daily completion counter.
  const HabitCompletionButton({
    super.key,
    required this.count,
    required this.target,
    required this.onChanged,
  });

  /// Current repetition count.
  final int count;

  /// Repetitions required for full completion.
  final int target;

  /// Sets the new repetition count.
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final completed = count >= target;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Decrease completion count',
          onPressed: count == 0 ? null : () => onChanged(count - 1),
          iconSize: LockinDimensions.iconControl,
          icon: const Icon(Icons.remove),
        ),
        Semantics(
          label: '$count of $target repetitions',
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 32),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (completed) ...[
                  Icon(
                    Icons.check,
                    size: LockinDimensions.iconInline,
                    color: colors.success,
                  ),
                  const SizedBox(width: LockinSpacing.space1),
                ],
                Text(
                  '$count / $target',
                  style: typography.titleM.copyWith(
                    color: completed ? colors.success : colors.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Increase completion count',
          onPressed: () => onChanged(count + 1),
          iconSize: LockinDimensions.iconControl,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
