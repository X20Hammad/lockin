// Animated circular focus countdown derived from persisted session timestamps.

import 'package:material_ui/material_ui.dart';

/// Large timer face with progress and remaining duration.
class FocusTimerDisplay extends StatelessWidget {
  /// Creates the focus timer display.
  const FocusTimerDisplay({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
  });

  /// Current remaining seconds.
  final int remainingSeconds;

  /// Planned session length.
  final int totalSeconds;
  @override
  Widget build(BuildContext context) {
    final dimension = MediaQuery.sizeOf(context).width - 48;
    final timerSize = dimension.clamp(0.0, 280.0).toDouble();
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    final progress = totalSeconds == 0
        ? 0.0
        : 1 - remainingSeconds / totalSeconds;
    return SizedBox.square(
      dimension: timerSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: progress.clamp(0, 1),
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Text(
              '$minutes:$seconds',
              key: ValueKey('$minutes:$seconds'),
              style: Theme.of(context).textTheme.displayLarge
                  ?.copyWith(fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }
}
