// Active habit list with daily filters, progress summary, and streak-aware rows.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/today_provider.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../application/habits_providers.dart';
import '../domain/habit_query.dart';
import 'widgets/habit_tile.dart';

/// Active habits and today's consistency overview.
class HabitsScreen extends ConsumerWidget {
  /// Creates the Habits tab.
  const HabitsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(habitsProvider);
    final today = ref.watch(todayProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Consistency system'), Text('Habits')],
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final filter in HabitFilter.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(switch (filter) {
                        HabitFilter.all => 'All',
                        HabitFilter.dueToday => 'Due today',
                        HabitFilter.completedToday => 'Completed today',
                      }),
                      selected: ref.watch(habitFilterProvider) == filter,
                      onSelected: (_) => ref
                          .read(habitFilterProvider.notifier)
                          .setFilter(filter),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: result.when(
              loading: () => ListView(
                padding: EdgeInsets.all(AppConstants.spacing16),
                children: [
                  LockinSkeleton(height: 86),
                  SizedBox(height: AppConstants.spacing12),
                  LockinSkeleton(height: 86),
                  SizedBox(height: AppConstants.spacing12),
                  LockinSkeleton(height: 86),
                ],
              ),
              error: (_, _) => EmptyState(
                icon: Icons.error_outline,
                title: 'Habits could not load',
                message: 'Try loading your habits again.',
                actionLabel: 'Retry',
                onAction: () => ref.invalidate(habitsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return EmptyState(
                    icon: Icons.repeat,
                    title: 'No habits here yet',
                    message: 'Create a recurring habit and start building consistency.',
                    actionLabel: 'New habit',
                    onAction: () => context.push(RoutePaths.habitNewLocation),
                  );
                }
                final dueToday = items
                    .where((item) => item.commitment.isDueOn(today))
                    .toList(growable: false);
                final complete = dueToday
                    .where((item) => item.isCompletedOn(today))
                    .length;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: LockinPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const LockinEyebrow('Today’s consistency'),
                                Text(
                                  '$complete / ${dueToday.length}',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: 0,
                                end: dueToday.isEmpty
                                    ? 0
                                    : complete / dueToday.length,
                              ),
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) =>
                                  LinearProgressIndicator(value: value),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        key: const PageStorageKey('habits-list'),
                        itemCount: items.length,
                        itemBuilder: (context, index) =>
                            HabitTile(item: items[index]),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.habitNewLocation),
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
    );
  }
}
