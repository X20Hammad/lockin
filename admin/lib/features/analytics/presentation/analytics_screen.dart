// Responsive deterministic platform analytics dashboard.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/analytics_providers.dart';
import '../domain/analytics_models.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(analyticsRangeProvider);
    final snapshot = ref.watch(analyticsSnapshotProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        return snapshot.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('Demo analytics could not load.')),
          data: (data) => ListView(
            padding: EdgeInsets.fromLTRB(
              compact ? 16 : 24,
              12,
              compact ? 16 : 24,
              32,
            ),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DEMO ANALYTICS',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Fictional platform trends and deterministic comparisons.',
                          ),
                        ],
                      ),
                      SizedBox(
                        width: compact ? double.infinity : 180,
                        child: DropdownButtonFormField<AnalyticsRange>(
                          initialValue: range,
                          decoration: const InputDecoration(
                            labelText: 'Date range',
                          ),
                          items: AnalyticsRange.values
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(value.label),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              ref
                                  .read(analyticsRangeProvider.notifier)
                                  .setRange(value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final metric in data.metrics)
                    _MetricCard(metric: metric),
                ],
              ),
              const SizedBox(height: 12),
              if (compact)
                Column(
                  children: [
                    _LineCard(
                      title: 'User registration growth',
                      points: data.registrations,
                    ),
                    _LineCard(
                      title: 'Active-user trend',
                      points: data.activeUsers,
                    ),
                    _LineCard(
                      title: 'Task completion trend',
                      points: data.taskCompletion,
                    ),
                    _BarCard(title: 'Feature usage', points: data.featureUsage),
                  ],
                )
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _LineCard(
                      title: 'User registration growth',
                      points: data.registrations,
                    ),
                    _LineCard(
                      title: 'Active-user trend',
                      points: data.activeUsers,
                    ),
                    _LineCard(
                      title: 'Task completion trend',
                      points: data.taskCompletion,
                    ),
                    _LineCard(
                      title: 'Habit tracking activity',
                      points: data.habitActivity,
                    ),
                    _LineCard(
                      title: 'Focus session activity',
                      points: data.focusActivity,
                    ),
                    _BarCard(title: 'Feature usage', points: data.featureUsage),
                  ],
                ),
              const SizedBox(height: 12),
              Text(
                'New versus returning users',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              const Text(
                'Demo assumption: 35% of active users are new in the selected period; no real identity transition data is available.',
              ),
              const SizedBox(height: 12),
              if (compact)
                Column(
                  children: [
                    _BarCard(
                      title: 'Reports by category',
                      points: data.reportCategories,
                    ),
                    _BarCard(
                      title: 'Reports by priority',
                      points: data.reportPriorities,
                    ),
                    _BarCard(
                      title: 'Report status',
                      points: data.reportStatuses,
                    ),
                    _BarCard(
                      title: 'Feedback categories',
                      points: data.feedbackCategories,
                    ),
                    _BarCard(
                      title: 'Feedback ratings',
                      points: data.feedbackRatings,
                    ),
                    _LineCard(
                      title: 'Content publication activity',
                      points: data.contentPublication,
                    ),
                    _BarCard(
                      title: 'Challenge status distribution',
                      points: data.challengeStatuses,
                    ),
                  ],
                )
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _BarCard(
                      title: 'Reports by category',
                      points: data.reportCategories,
                    ),
                    _BarCard(
                      title: 'Reports by priority',
                      points: data.reportPriorities,
                    ),
                    _BarCard(
                      title: 'Report status',
                      points: data.reportStatuses,
                    ),
                    _BarCard(
                      title: 'Feedback categories',
                      points: data.feedbackCategories,
                    ),
                    _BarCard(
                      title: 'Feedback ratings',
                      points: data.feedbackRatings,
                    ),
                    _LineCard(
                      title: 'Content publication activity',
                      points: data.contentPublication,
                    ),
                    _BarCard(
                      title: 'Challenge status distribution',
                      points: data.challengeStatuses,
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});
  final AnalyticsMetric metric;
  @override
  Widget build(BuildContext context) {
    final positive = metric.percentChange >= 0;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(metric.label, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 6),
              Text(
                '${metric.current}',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    positive ? Icons.trending_up : Icons.trending_down,
                    size: 16,
                    color: positive ? scheme.primary : scheme.error,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${metric.percentChange.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: positive ? scheme.primary : scheme.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(metric.description),
            ],
          ),
        ),
      ),
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({required this.title, required this.points});
  final String title;
  final List<AnalyticsPoint> points;
  @override
  Widget build(BuildContext context) {
    final maxValue = points.fold<int>(
      1,
      (max, point) => point.value > max ? point.value : max,
    );
    return SizedBox(
      width: 360,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              if (points.isEmpty)
                const Text('No demo data in this period.')
              else
                SizedBox(
                  height: 130,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final point in points)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${point.value}',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 4),
                              Container(
                                height: 70 * point.value / maxValue,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                point.label,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarCard extends StatelessWidget {
  const _BarCard({required this.title, required this.points});
  final String title;
  final List<AnalyticsCategoryPoint> points;
  @override
  Widget build(BuildContext context) {
    final maxValue = points.fold<int>(
      1,
      (max, point) => point.value > max ? point.value : max,
    );
    return SizedBox(
      width: 360,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              if (points.isEmpty)
                const Text('No demo data.')
              else
                for (final point in points) ...[
                  Text(point.label),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(value: point.value / maxValue),
                  const SizedBox(height: 4),
                  Text(
                    '${point.value}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          ),
        ),
      ),
    );
  }
}
