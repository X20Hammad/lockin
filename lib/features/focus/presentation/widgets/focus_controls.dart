// Accessible focus session start, pause, resume, finish, and cancel controls.

import 'package:material_ui/material_ui.dart';

import '../../domain/focus_session.dart';

/// Button set driven by the current focus session state.
class FocusControls extends StatelessWidget {
  /// Creates focus controls.
  const FocusControls({
    super.key,
    required this.session,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onFinish,
    required this.onCancel,
    this.busy = false,
  });

  /// Active or recently finished session.
  final FocusSession? session;

  /// Starts an idle session.
  final VoidCallback onStart;

  /// Pauses a running session.
  final VoidCallback onPause;

  /// Resumes a paused session.
  final VoidCallback onResume;

  /// Finishes early.
  final VoidCallback onFinish;

  /// Cancels after confirmation.
  final VoidCallback onCancel;

  /// Disables actions while persistence completes.
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final status = session?.status;
    if (status == null ||
        status == FocusSessionStatus.completed ||
        status == FocusSessionStatus.cancelled)
      return FilledButton.icon(
        onPressed: busy ? null : onStart,
        icon: const Icon(Icons.play_arrow),
        label: const Text('Start focus'),
      );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        if (status == FocusSessionStatus.running)
          FilledButton.icon(
            onPressed: busy ? null : onPause,
            icon: const Icon(Icons.pause),
            label: const Text('Pause'),
          )
        else
          FilledButton.icon(
            onPressed: busy ? null : onResume,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Resume'),
          ),
        OutlinedButton.icon(
          onPressed: busy ? null : onFinish,
          icon: const Icon(Icons.stop),
          label: const Text('End session'),
        ),
        TextButton.icon(
          onPressed: busy ? null : onCancel,
          icon: const Icon(Icons.close),
          label: const Text('Cancel'),
        ),
      ],
    );
  }
}
