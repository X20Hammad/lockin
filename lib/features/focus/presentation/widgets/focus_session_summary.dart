// Concise focus session completion summary and history row.

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/lockin_components.dart';
import '../../domain/focus_session.dart';

/// Displays completed session details.
class FocusSessionSummary extends StatelessWidget {
  /// Creates a session summary.
  const FocusSessionSummary({super.key, required this.session});

  /// Session to summarize.
  final FocusSession session;
  @override
  Widget build(BuildContext context) => LockinPanel(
    accent: session.status == FocusSessionStatus.completed,
    child: Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.75, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 420),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) => Transform.scale(
            scale: scale,
            child: child,
          ),
          child: Icon(
            session.status == FocusSessionStatus.completed
                ? Icons.check_circle_outline_rounded
                : Icons.cancel_outlined,
            size: AppConstants.iconLarge + AppConstants.spacing16,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(height: AppConstants.spacing8),
        Text(
          session.status == FocusSessionStatus.completed
              ? 'Session complete'
              : 'Session cancelled',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(session.taskTitle ?? 'General focus'),
        Text('${session.elapsedSeconds ~/ 60} minutes focused'),
      ],
    ),
  );
}
