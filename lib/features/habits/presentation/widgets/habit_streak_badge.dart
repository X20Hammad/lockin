// Compact accessible current-streak indicator.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_typography.dart';

/// Displays a streak count as quiet inline metadata.
class HabitStreakBadge extends StatelessWidget {
  /// Creates a streak badge.
  const HabitStreakBadge({super.key, required this.count});

  /// Current streak length.
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final label = count == 1 ? '1 day streak' : '$count day streak';
    return Semantics(
      label: 'Current streak: $count',
      child: ExcludeSemantics(
        child: Text(
          label,
          style: typography.bodyS.copyWith(color: colors.inkSecondary),
        ),
      ),
    );
  }
}
