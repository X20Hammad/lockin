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
      avatar: const Icon(Icons.local_fire_department_outlined, size: 18),
      label: Text('$count day${count == 1 ? '' : 's'}'),
    ),
  );
}
