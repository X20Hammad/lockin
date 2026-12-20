// Deterministic demo dashboard data; never represented as live data.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/dashboard_models.dart';
import '../domain/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => const DemoDashboardRepository(),
);

final class DemoDashboardRepository implements DashboardRepository {
  const DemoDashboardRepository();

  static final _baseTime = DateTime.utc(2026, 12, 17, 12);

  @override
  Future<DashboardSnapshot> loadDashboard(DashboardRange range) async {
    final scale = switch (range) {
      DashboardRange.sevenDays => 1,
      DashboardRange.thirtyDays => 4,
      DashboardRange.ninetyDays => 11,
    };
    final trendCount = range == DashboardRange.sevenDays
        ? 7
        : range == DashboardRange.thirtyDays
        ? 10
        : 12;
    final trend = <DashboardTrendPoint>[];
    for (var index = 0; index < trendCount; index++) {
      final growth = index * scale;
      trend.add(
        DashboardTrendPoint(
          label: range == DashboardRange.sevenDays
              ? 'Day ${index + 1}'
              : 'P${index + 1}',
          users: 1120 + growth * 12,
          activeUsers: 420 + growth * 5 + (index.isEven ? 18 : 8),
        ),
      );
    }
    return DashboardSnapshot(
      metrics: [
        DashboardMetric(
          label: 'Total registered users',
          value: 2480 + scale * 20,
          comparison: 8.4,
          iconName: 'users',
        ),
        DashboardMetric(
          label: 'Active users',
          value: 1186 + scale * 8,
          comparison: 5.2,
          iconName: 'active',
        ),
        DashboardMetric(
          label: 'New users this month',
          value: 184 * scale,
          comparison: 12.8,
          iconName: 'new_user',
        ),
        DashboardMetric(
          label: 'Tasks completed',
          value: 18430 + scale * 600,
          comparison: 9.1,
          iconName: 'tasks',
        ),
        DashboardMetric(
          label: 'Habits tracked',
          value: 3420 + scale * 90,
          comparison: 4.6,
          iconName: 'habits',
        ),
        DashboardMetric(
          label: 'Focus sessions',
          value: 6270 + scale * 120,
          comparison: 7.3,
          iconName: 'focus',
        ),
        DashboardMetric(
          label: 'Books saved',
          value: 940 + scale * 24,
          comparison: 3.9,
          iconName: 'books',
        ),
        DashboardMetric(
          label: 'Challenges created',
          value: 318 + scale * 12,
          comparison: -1.8,
          iconName: 'challenges',
        ),
      ],
      trends: trend,
      featureUsage: [
        FeatureUsage(label: 'Tasks', value: 320 * scale),
        FeatureUsage(label: 'Habits', value: 260 * scale),
        FeatureUsage(label: 'Focus', value: 210 * scale),
        FeatureUsage(label: 'Study Hub', value: 140 * scale),
        FeatureUsage(label: 'Money', value: 175 * scale),
        FeatureUsage(label: 'Challenges', value: 95 * scale),
      ],
      activities: await filterActivities(range, null),
      systemStatus: const [
        DemoSystemItem(
          name: 'Admin application',
          status: DemoSystemStatus.available,
          detail: 'Simulated available',
        ),
        DemoSystemItem(
          name: 'Database/backend',
          status: DemoSystemStatus.simulated,
          detail: 'No backend connected',
        ),
        DemoSystemItem(
          name: 'Authentication',
          status: DemoSystemStatus.simulated,
          detail: 'Local demo session',
        ),
        DemoSystemItem(
          name: 'Storage',
          status: DemoSystemStatus.simulated,
          detail: 'Not configured',
        ),
        DemoSystemItem(
          name: 'Notifications',
          status: DemoSystemStatus.simulated,
          detail: 'Status not measured',
        ),
      ],
    );
  }

  @override
  Future<List<DemoPlatformActivity>> filterActivities(
    DashboardRange range,
    DemoActivityCategory? category,
  ) async {
    final activityCount = switch (range) {
      DashboardRange.sevenDays => 8,
      DashboardRange.thirtyDays => 12,
      DashboardRange.ninetyDays => 16,
    };
    final categories = DemoActivityCategory.values;
    final identities = [
      'Aisha K.',
      'Hassan R.',
      'Mina Z.',
      'Omar S.',
      'Demo User',
    ];
    final descriptions = [
      'registered a demo account',
      'completed a demo task',
      'completed a demo habit',
      'finished a demo Focus session',
      'unlocked a demo achievement',
      'created a demo challenge',
      'saved a demo book',
    ];
    final all = <DemoPlatformActivity>[];
    for (var index = 0; index < activityCount; index++) {
      final itemCategory = categories[index % categories.length];
      all.add(
        DemoPlatformActivity(
          id: 'demo-$index',
          category: itemCategory,
          description:
              '${identities[index % identities.length]} ${descriptions[itemCategory.index]}',
          timestamp: _baseTime.subtract(Duration(hours: index * 7 + 2)),
        ),
      );
    }
    if (category == null) return all;
    return all.where((item) => item.category == category).toList();
  }
}
