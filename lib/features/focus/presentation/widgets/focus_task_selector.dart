// Active task selector for task-linked or general focus sessions.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../today/application/today_providers.dart';

/// Selects an active open task, or leaves the session general.
class FocusTaskSelector extends ConsumerWidget {
  /// Creates the task selector.
  const FocusTaskSelector({
    super.key,
    required this.selectedId,
    required this.onSelected,
    required this.enabled,
  });

  /// Selected task UUID, or null for general focus.
  final String? selectedId;

  /// Reports selection changes.
  final ValueChanged<String?> onSelected;

  /// Whether task selection is enabled.
  final bool enabled;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(allActiveTaskItemsProvider)
      .when(
        loading: () => const LinearProgressIndicator(),
        error: (_, _) => TextButton.icon(
          onPressed: () => ref.invalidate(allActiveTaskItemsProvider),
          icon: const Icon(Icons.refresh),
          label: const Text('Tasks could not be loaded. Retry'),
        ),
        data: (items) {
          final open = items.where((item) => !item.isCompleted).toList();
          final currentId = open.any((item) => item.commitment.id == selectedId)
              ? selectedId
              : null;
          return DropdownButtonFormField<String?>(
            initialValue: currentId,
            decoration: const InputDecoration(labelText: 'Focus on'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('General focus'),
              ),
              for (final item in open)
                DropdownMenuItem<String?>(
                  value: item.commitment.id,
                  child: Text(
                    item.commitment.title,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: enabled ? onSelected : null,
          );
        },
      );
}
