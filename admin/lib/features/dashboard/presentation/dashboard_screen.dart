// Interactive demo platform overview dashboard.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../application/dashboard_providers.dart';
import '../domain/dashboard_models.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(dashboardRangeProvider);
    final category = ref.watch(dashboardActivityCategoryProvider);
    final snapshot = ref.watch(dashboardSnapshotProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1050;
        final padding = constraints.maxWidth < 700 ? 16.0 : 24.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(padding, 8, padding, 32),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Platform overview',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'DEMO DATA — deterministic sample, not live platform activity',
                    ),
                  ],
                ),
                DropdownButton<DashboardRange>(
                  value: range,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final item in DashboardRange.values)
                      DropdownMenuItem(value: item, child: Text(item.label)),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(dashboardRangeProvider.notifier).select(value);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            snapshot.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 80),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('The demo dashboard could not load.'),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: () =>
                            ref.invalidate(dashboardSnapshotProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (data) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _MetricGrid(metrics: data.metrics),
                  const SizedBox(height: 16),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _GrowthChart(trends: data.trends),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: _FeatureUsage(usage: data.featureUsage),
                        ),
                      ],
                    )
                  else ...[
                    _GrowthChart(trends: data.trends),
                    const SizedBox(height: 16),
                    _FeatureUsage(usage: data.featureUsage),
                  ],
                  const SizedBox(height: 16),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _ActivityFeed(
                            activities: data.activities,
                            category: category,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: _SystemStatus(status: data.systemStatus),
                        ),
                      ],
                    )
                  else ...[
                    _ActivityFeed(
                      activities: data.activities,
                      category: category,
                    ),
                    const SizedBox(height: 16),
                    _SystemStatus(status: data.systemStatus),
                  ],
                  const SizedBox(height: 16),
                  const _QuickActions(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.metrics});
  final List<DashboardMetric> metrics;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 1200
          ? 4
          : constraints.maxWidth >= 700
          ? 2
          : 1;
      return GridView.count(
        crossAxisCount: columns,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: columns == 4 ? 1.75 : 2.25,
        children: [for (final metric in metrics) _MetricCard(metric: metric)],
      );
    },
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});
  final DashboardMetric metric;

  IconData get icon => switch (metric.iconName) {
    'users' => Icons.people_outline,
    'active' => Icons.wifi_tethering,
    'new_user' => Icons.person_add_alt,
    'tasks' => Icons.task_alt,
    'habits' => Icons.repeat,
    'focus' => Icons.center_focus_strong,
    'books' => Icons.menu_book_outlined,
    _ => Icons.emoji_events_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final positive = metric.comparison >= 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: scheme.secondary),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: positive
                        ? scheme.secondaryContainer
                        : scheme.errorContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        positive ? Icons.trending_up : Icons.trending_down,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text('${metric.comparison.abs().toStringAsFixed(1)}%'),
                    ],
                  ),
                ),
              ],
            ),
            Text(
              _formatNumber(metric.value),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(metric.label, style: Theme.of(context).textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}

class _GrowthChart extends StatelessWidget {
  const _GrowthChart({required this.trends});
  final List<DashboardTrendPoint> trends;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxValue = trends.fold<int>(
      1,
      (maximum, item) => item.users > maximum ? item.users : maximum,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'User growth and activity',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            const Text('DEMO DATA'),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: CustomPaint(
                painter: _TrendPainter(
                  points: trends,
                  maxValue: maxValue,
                  primary: scheme.primary,
                  secondary: scheme.secondary,
                  grid: scheme.outlineVariant,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                Icon(Icons.circle, size: 10),
                SizedBox(width: 6),
                Text('Registered'),
                SizedBox(width: 16),
                Icon(Icons.circle, size: 10, color: Colors.cyan),
                SizedBox(width: 6),
                Text('Active'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.points,
    required this.maxValue,
    required this.primary,
    required this.secondary,
    required this.grid,
  });
  final List<DashboardTrendPoint> points;
  final int maxValue;
  final Color primary;
  final Color secondary;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var index = 0; index <= 4; index++) {
      final y = size.height * index / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    if (points.length < 2) return;
    final step = size.width / (points.length - 1);
    for (final series in [(primary, true), (secondary, false)]) {
      final paint = Paint()
        ..color = series.$1
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      for (var index = 0; index < points.length - 1; index++) {
        final aValue = series.$2
            ? points[index].users
            : points[index].activeUsers;
        final bValue = series.$2
            ? points[index + 1].users
            : points[index + 1].activeUsers;
        final a = Offset(
          index * step,
          size.height - (aValue / maxValue * size.height),
        );
        final b = Offset(
          (index + 1) * step,
          size.height - (bValue / maxValue * size.height),
        );
        canvas.drawLine(a, b, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      points != oldDelegate.points || maxValue != oldDelegate.maxValue;
}

class _FeatureUsage extends StatelessWidget {
  const _FeatureUsage({required this.usage});
  final List<FeatureUsage> usage;

  @override
  Widget build(BuildContext context) {
    final maxValue = usage.fold<int>(
      1,
      (maximum, item) => item.value > maximum ? item.value : maximum,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Feature usage',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            const Text('DEMO DATA'),
            const SizedBox(height: 12),
            for (final item in usage)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(item.label)),
                        Text(_formatNumber(item.value)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: item.value / maxValue),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActivityFeed extends ConsumerWidget {
  const _ActivityFeed({required this.activities, required this.category});
  final List<DemoPlatformActivity> activities;
  final DemoActivityCategory? category;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent platform activity',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text('Fictional demo identities'),
          const SizedBox(height: 12),
          DropdownButton<DemoActivityCategory?>(
            value: category,
            underline: const SizedBox.shrink(),
            hint: const Text('All categories'),
            items: [
              const DropdownMenuItem(
                value: null,
                child: Text('All categories'),
              ),
              for (final item in DemoActivityCategory.values)
                DropdownMenuItem(
                  value: item,
                  child: Text(_categoryLabel(item)),
                ),
            ],
            onChanged: (value) => ref
                .read(dashboardActivityCategoryProvider.notifier)
                .select(value),
          ),
          if (activities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('No demo activity in this category.')),
            )
          else
            for (final activity in activities.take(8))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  child: Icon(_activityIcon(activity.category)),
                ),
                title: Text(activity.description),
                subtitle: Text(
                  '${_categoryLabel(activity.category)} · ${_formatTime(activity.timestamp)}',
                ),
              ),
        ],
      ),
    ),
  );
}

class _SystemStatus extends StatelessWidget {
  const _SystemStatus({required this.status});
  final List<DemoSystemItem> status;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('System status', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text('SIMULATED STATUS'),
          for (final item in status)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                item.status == DemoSystemStatus.available
                    ? Icons.check_circle_outline
                    : Icons.science_outlined,
              ),
              title: Text(item.name),
              subtitle: Text(item.detail),
            ),
        ],
      ),
    ),
  );
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick actions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => context.go(AdminRoutes.users),
                icon: const Icon(Icons.people_outline),
                label: const Text('View Users'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go(AdminRoutes.content),
                icon: const Icon(Icons.library_books_outlined),
                label: const Text('Manage Content'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go(AdminRoutes.challenges),
                icon: const Icon(Icons.emoji_events_outlined),
                label: const Text('Challenges'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go(AdminRoutes.reports),
                icon: const Icon(Icons.report_outlined),
                label: const Text('Reports'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go(AdminRoutes.analytics),
                icon: const Icon(Icons.query_stats_outlined),
                label: const Text('Analytics'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go(AdminRoutes.settings),
                icon: const Icon(Icons.settings_outlined),
                label: const Text('Settings'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

String _formatNumber(int value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
  return '$value';
}

String _categoryLabel(DemoActivityCategory category) => switch (category) {
  DemoActivityCategory.registration => 'Registration',
  DemoActivityCategory.task => 'Task',
  DemoActivityCategory.habit => 'Habit',
  DemoActivityCategory.focus => 'Focus',
  DemoActivityCategory.achievement => 'Achievement',
  DemoActivityCategory.challenge => 'Challenge',
  DemoActivityCategory.study => 'Study Hub',
};

IconData _activityIcon(DemoActivityCategory category) => switch (category) {
  DemoActivityCategory.registration => Icons.person_add_alt,
  DemoActivityCategory.task => Icons.task_alt,
  DemoActivityCategory.habit => Icons.repeat,
  DemoActivityCategory.focus => Icons.center_focus_strong,
  DemoActivityCategory.achievement => Icons.verified_outlined,
  DemoActivityCategory.challenge => Icons.emoji_events_outlined,
  DemoActivityCategory.study => Icons.menu_book_outlined,
};

String _formatTime(DateTime timestamp) {
  final local = timestamp.toLocal();
  return '${local.month}/${local.day}/${local.year} '
      '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}
