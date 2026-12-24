// Calm Quiet Ledger focus session completion summary.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../domain/focus_session.dart';

/// Displays completed or cancelled session details.
class FocusSessionSummary extends StatelessWidget {
  /// Creates a session summary.
  const FocusSessionSummary({super.key, required this.session});

  /// Session to summarize.
  final FocusSession session;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final completed = session.status == FocusSessionStatus.completed;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          children: [
            Icon(
              completed ? Icons.check_circle_outline : Icons.cancel_outlined,
              size: LockinDimensions.touchTarget,
              color: completed ? colors.success : colors.inkSecondary,
            ),
            const SizedBox(height: LockinSpacing.space4),
            Text(
              completed ? 'Session complete' : 'Session cancelled',
              style: typography.displayM.copyWith(color: colors.ink),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: LockinSpacing.space2),
            Text(
              session.taskTitle ?? 'General focus',
              style: typography.bodyM.copyWith(color: colors.inkSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: LockinSpacing.space1),
            Text(
              '${session.elapsedSeconds ~/ 60} minutes focused',
              style: typography.bodyS.copyWith(color: colors.inkTertiary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
