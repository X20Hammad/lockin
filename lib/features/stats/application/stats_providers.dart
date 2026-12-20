// Reactive statistics range, record streams, and calculated dashboard state.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/commitment.dart';
import '../../../core/domain/completion.dart';
import '../../../core/domain/repositories/commitment_repository.dart';
import '../../../core/domain/repositories/completion_repository.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/providers/today_provider.dart';
import '../../habits/application/habits_providers.dart';
import '../domain/stats_calculator.dart';
import '../domain/stats_period.dart';
import '../domain/stats_snapshot.dart';

/// Selected statistics period.
final statsPeriodProvider = NotifierProvider<StatsPeriodNotifier, StatsPeriod>(
  StatsPeriodNotifier.new,
);

/// Owns the selected statistics period.
class StatsPeriodNotifier extends Notifier<StatsPeriod> {
  @override
  StatsPeriod build() => StatsPeriod.thisWeek;

  /// Changes the selected period.
  void select(StatsPeriod period) => state = period;
}

/// Active filter date range, ending at today.
final statsDateRangeProvider = Provider<StatsDateRange>(
  (ref) =>
      statsDateRange(ref.watch(statsPeriodProvider), ref.watch(todayProvider)),
);

/// Rolling 365 day start for streak and heatmap data.
final statsHeatmapStartProvider = Provider(
  (ref) => ref.watch(todayProvider).addDays(-364),
);

/// All commitments, including archived history.
final statsCommitmentsProvider = StreamProvider<List<Commitment>>(
  (ref) => ref
      .watch(commitmentRepositoryProvider)
      .watchAll(const CommitmentFilter(status: null, newestFirst: false)),
);

/// Real completion records needed for the heatmap and selected-window statistics.
final statsCompletionsProvider = StreamProvider<List<Completion>>((ref) {
  final heatmapStart = ref.watch(statsHeatmapStartProvider);
  final selectedStart = ref.watch(statsDateRangeProvider).from;
  final from = selectedStart < heatmapStart ? selectedStart : heatmapStart;
  final to = ref.watch(todayProvider);
  return ref.watch(completionRepositoryProvider).watchInRange(from, to);
});

/// Calculated statistics shared by the cards, trends, and heatmap.
final statsSnapshotProvider = Provider<AsyncValue<StatsSnapshot>>((ref) {
  final commitments = ref.watch(statsCommitmentsProvider);
  final completions = ref.watch(statsCompletionsProvider);
  final habits = ref.watch(activeHabitsProvider);
  if (commitments.hasError)
    return AsyncValue.error(commitments.error!, commitments.stackTrace!);
  if (completions.hasError)
    return AsyncValue.error(completions.error!, completions.stackTrace!);
  if (habits.hasError)
    return AsyncValue.error(habits.error!, habits.stackTrace!);
  if (!commitments.hasValue || !completions.hasValue || !habits.hasValue)
    return const AsyncValue.loading();
  return AsyncValue.data(
    calculateStats(
      commitments: commitments.value!,
      completions: completions.value!,
      activeHabits: habits.value!,
      range: ref.watch(statsDateRangeProvider),
      heatmapStart: ref.watch(statsHeatmapStartProvider),
      today: ref.watch(todayProvider),
    ),
  );
});
