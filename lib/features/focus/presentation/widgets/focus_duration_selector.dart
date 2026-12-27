// Preset and custom focus duration selection.

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/lockin_components.dart';
import '../../domain/focus_timer.dart';

/// Compact duration presets and custom minute input.
class FocusDurationSelector extends StatelessWidget {
  /// Creates the duration selector.
  const FocusDurationSelector({
    super.key,
    required this.minutes,
    required this.customController,
    required this.onSelected,
    required this.enabled,
  });

  /// Selected duration in minutes.
  final int minutes;

  /// Custom duration input.
  final TextEditingController customController;

  /// Called when a preset is selected.
  final ValueChanged<int> onSelected;

  /// Whether duration changes are allowed.
  final bool enabled;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Focus length', style: Theme.of(context).textTheme.titleMedium),
      Wrap(
        spacing: 8,
        children: [
          for (final value in focusDurationPresets)
            lockinChoiceChip(
              context: context,
              label: '$value min',
              selected: minutes == value,
              enabled: enabled,
              onTap: () => onSelected(value),
            ),
        ],
      ),
      TextFormField(
        controller: customController,
        enabled: enabled,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Custom minutes (1–240)',
          suffixText: 'min',
        ),
        onFieldSubmitted: (value) {
          final parsed = int.tryParse(value);
          if (parsed != null && parsed >= 1 && parsed <= 240) {
            onSelected(parsed);
          }
        },
      ),
    ],
  );
}
