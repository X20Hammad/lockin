// Quiet Ledger habit list with a single filter lane, consistency rule, and rows.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/providers/today_provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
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
    final filter = ref.watch(habitFilterProvider);
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    return LockinPage(
      contentWidth: LockinPageContentWidth.reading,
      bottomClearance: LockinPageBottomClearance.navigation,
      appBarActions: [
        IconButton(
          tooltip: 'New habit',
          onPressed: () {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
            context.push(RoutePaths.habitNewLocation);
          },
          icon: const Icon(Icons.add),
        ),
      ],
      header: const LockinPageHeader(title: 'Habits'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HabitFilterBar(
            selected: filter,
            onSelected: (value) {
              if (filter == value) return;
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
              ref.read(habitFilterProvider.notifier).setFilter(value);
            },
          ),
          const SizedBox(height: LockinSpacing.space3),
          result.when(
            loading: () => const _HabitListSkeleton(),
            error: (_, _) => LockinEmptyState(
              icon: Icons.error_outline,
              title: 'Habits could not load',
              message: 'Try loading your habits again.',
              actionLabel: 'Retry',
              onAction: () {
                lockinHaptic(
                  enabled: haptics,
                  kind: LockinHapticKind.selection,
                );
                ref.invalidate(habitsProvider);
              },
              danger: true,
            ),
            data: (items) {
              if (items.isEmpty) {
                return LockinEmptyState(
                  icon: Icons.repeat,
                  title: 'No habits here yet',
                  message: 'Create a recurring habit and start building consistency.',
                  actionLabel: 'New habit',
                  onAction: () {
                    lockinHaptic(
                      enabled: haptics,
                      kind: LockinHapticKind.light,
                    );
                    context.push(RoutePaths.habitNewLocation);
                  },
                );
              }
              final dueToday = items
                  .where((item) => item.commitment.isDueOn(today))
                  .toList(growable: false);
              final complete = dueToday
                  .where((item) => item.isCompletedOn(today))
                  .length;
              final progress = dueToday.isEmpty
                  ? 0.0
                  : complete / dueToday.length;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ConsistencySummary(
                    complete: complete,
                    total: dueToday.length,
                    progress: progress,
                  ),
                  Column(
                    key: const PageStorageKey('habits-list'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [for (final item in items) HabitTile(item: item)],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HabitFilterBar extends StatelessWidget {
  const _HabitFilterBar({required this.selected, required this.onSelected});

  final HabitFilter selected;
  final ValueChanged<HabitFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (final option in HabitFilter.values) {
      if (children.isNotEmpty) {
        children.add(const SizedBox(width: LockinSpacing.space2));
      }
      children.add(
        lockinChoiceChip(
          context: context,
          key: ValueKey('habit-filter-${option.name}'),
          label: switch (option) {
            HabitFilter.all => 'All',
            HabitFilter.dueToday => 'Due today',
            HabitFilter.completedToday => 'Completed today',
          },
          selected: selected == option,
          onTap: () => onSelected(option),
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: children),
    );
  }
}

class _ConsistencySummary extends StatelessWidget {
  const _ConsistencySummary({
    required this.complete,
    required this.total,
    required this.progress,
  });

  final int complete;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final clamped = progress.isNaN ? 0.0 : progress.clamp(0.0, 1.0).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: LockinSpacing.space1,
            bottom: LockinSpacing.space3,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Today’s consistency',
                  style: typography.bodyS.copyWith(color: colors.inkSecondary),
                ),
              ),
              const SizedBox(width: LockinSpacing.space2),
              Text(
                '$complete / $total',
                key: const ValueKey<String>('habits-consistency-value'),
                style: typography.labelM.copyWith(
                  color: colors.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: LockinSpacing.space2),
        Semantics(
          label: 'Habits completed today',
          value: '${(clamped * 100).round()}%',
          child: ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: clamped,
                minHeight: LockinSpacing.indicatorHeight,
                color: colors.progressFill,
                backgroundColor: colors.surfaceMuted,
              ),
            ),
          ),
        ),
        const SizedBox(height: LockinSpacing.space6),
      ],
    );
  }
}

class _HabitListSkeleton extends StatelessWidget {
  const _HabitListSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < 5; index++) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: LockinDimensions.habitRowMinHeight,
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: LockinSpacing.space3),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LockinSkeleton(height: 16, width: 180),
                        SizedBox(height: LockinSpacing.space2),
                        LockinSkeleton(height: 12, width: 120),
                      ],
                    ),
                  ),
                  SizedBox(width: LockinSpacing.space2),
                  LockinSkeleton(height: 20, width: 20),
                  SizedBox(width: LockinSpacing.space3),
                  LockinSkeleton(height: 20, width: 32),
                  SizedBox(width: LockinSpacing.space3),
                  LockinSkeleton(height: 20, width: 20),
                ],
              ),
            ),
          ),
          if (index < 4)
            Divider(
              height: LockinSpacing.hairline,
              thickness: LockinSpacing.hairline,
              color: colors.border,
            ),
        ],
      ],
    );
  }
}
