// Concise focus session completion summary and history row.

import 'package:material_ui/material_ui.dart';

import '../../domain/focus_session.dart';

/// Displays completed session details.
class FocusSessionSummary extends StatelessWidget {
  /// Creates a session summary.
  const FocusSessionSummary({super.key, required this.session});

  /// Session to summarize.
  final FocusSession session;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(
        session.status == FocusSessionStatus.completed
            ? Icons.check_circle_outline
            : Icons.cancel_outlined,
        size: 44,
        color: Theme.of(context).colorScheme.primary,
      ),
      const SizedBox(height: 8),
      Text(
        session.status == FocusSessionStatus.completed
            ? 'Session complete'
            : 'Session cancelled',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      Text(session.taskTitle ?? 'General focus'),
      Text('${session.elapsedSeconds ~/ 60} minutes focused'),
    ],
  );
}
