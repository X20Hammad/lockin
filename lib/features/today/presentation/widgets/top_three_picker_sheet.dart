// Selects up to three active tasks for the date-scoped Top 3.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/calendar_date.dart';
import '../../application/today_providers.dart';

/// Bottom sheet for adding active tasks to today's Top 3.
class TopThreePickerSheet extends ConsumerWidget {
  /// Creates a picker scoped to [date].
  const TopThreePickerSheet({
    super.key,
    required this.date,
    required this.selectedIds,
  });

  /// Local day receiving selections.
  final CalendarDate date;

  /// IDs already occupying slots.
  final Set<String> selectedIds;
  @override
  Widget build(BuildContext context, WidgetRef ref) => SafeArea(
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * .65,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Choose a task',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(
            child: ref
                .watch(allActiveTaskItemsProvider)
                .when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: TextButton.icon(
                      onPressed: () =>
                          ref.invalidate(allActiveTaskItemsProvider),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tasks are unavailable. Retry'),
                    ),
                  ),
                  data: (items) {
                    final choices = items.where(
                      (item) => !selectedIds.contains(item.commitment.id),
                    );
                    if (choices.isEmpty) {
                      return const Center(
                        child: Text('No other active tasks available.'),
                      );
                    }
                    return ListView(
                      children: [
                        for (final item in choices)
                          ListTile(
                            title: Text(item.commitment.title),
                            subtitle: Text(
                              item.commitment.dueDate?.format() ??
                                  'No due date',
                            ),
                            trailing: const Icon(Icons.add),
                            onTap: () async {
                              try {
                                await ref
                                    .read(dailyTopThreeRepositoryProvider)
                                    .addTask(date, item.commitment.id);
                                if (context.mounted) Navigator.pop(context);
                              } on Exception {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Could not add this task to the Top 3.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                      ],
                    );
                  },
                ),
          ),
        ],
      ),
    ),
  );
}
