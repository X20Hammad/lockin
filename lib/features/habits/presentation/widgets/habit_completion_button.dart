// Accessible repetition counter for dated habit completions.

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/lockin_motion.dart';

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
  Widget build(BuildContext context) => LockinCompletionScale(
    completed: count >= target,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Decrease completion count',
          onPressed: count == 0 ? null : () => onChanged(count - 1),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Semantics(
          label: '$count of $target repetitions',
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            child: Text('$count / $target', key: ValueKey(count)),
          ),
        ),
        IconButton(
          tooltip: 'Increase completion count',
          onPressed: () => onChanged(count + 1),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    ),
  );
}
