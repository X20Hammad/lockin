// Accessible Quiet Ledger focus session start, pause, resume, finish, and cancel controls.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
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
        status == FocusSessionStatus.cancelled) {
      return ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: 56,
          minWidth: 160,
          maxWidth: 280,
        ),
        child: FilledButton.icon(
          onPressed: busy ? null : onStart,
          style: FilledButton.styleFrom(
            minimumSize: const Size(160, 56),
            padding: const EdgeInsets.symmetric(
              horizontal: LockinSpacing.space6,
            ),
          ),
          icon: const Icon(
            Icons.play_arrow,
            size: LockinDimensions.iconControl,
          ),
          label: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('Start focus'),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 56,
            minWidth: 160,
            maxWidth: 280,
          ),
          child: status == FocusSessionStatus.running
              ? FilledButton.icon(
                  onPressed: busy ? null : onPause,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(160, 56),
                    padding: const EdgeInsets.symmetric(
                      horizontal: LockinSpacing.space6,
                    ),
                  ),
                  icon: const Icon(
                    Icons.pause,
                    size: LockinDimensions.iconControl,
                  ),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Pause'),
                  ),
                )
              : FilledButton.icon(
                  onPressed: busy ? null : onResume,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(160, 56),
                    padding: const EdgeInsets.symmetric(
                      horizontal: LockinSpacing.space6,
                    ),
                  ),
                  icon: const Icon(
                    Icons.play_arrow,
                    size: LockinDimensions.iconControl,
                  ),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Resume'),
                  ),
                ),
        ),
        const SizedBox(height: LockinSpacing.space3),
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LockinDimensions.touchTarget,
            maxWidth: 280,
          ),
          child: OutlinedButton(
            onPressed: busy ? null : onFinish,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(160, LockinDimensions.touchTarget),
              padding: const EdgeInsets.symmetric(
                horizontal: LockinSpacing.space5,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.stop, size: LockinDimensions.iconControl),
                SizedBox(width: LockinSpacing.space2),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('End session'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: LockinSpacing.space3),
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LockinDimensions.touchTarget,
          ),
          child: TextButton.icon(
            onPressed: busy ? null : onCancel,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, LockinDimensions.touchTarget),
            ),
            icon: const Icon(Icons.close, size: LockinDimensions.iconControl),
            label: const Text('Cancel'),
          ),
        ),
      ],
    );
  }
}
