// Compact accessible current-streak indicator.

import 'package:material_ui/material_ui.dart';

/// Displays a streak count with an icon and text label.
class HabitStreakBadge extends StatelessWidget {
  /// Creates a streak badge.
  const HabitStreakBadge({super.key, required this.count});

  /// Current streak length.
  final int count;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Current streak: $count',
    child: Chip(
      avatar: Icon(
        Icons.bolt_rounded,
        size: 18,
        color: Theme.of(context).colorScheme.secondary,
      ),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 240),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: Text('$count', key: ValueKey(count)),
          ),
          const SizedBox(width: 3),
          Text('day${count == 1 ? '' : 's'}'),
        ],
      ),
    ),
  );
}
