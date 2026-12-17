// Riverpod providers for the demo platform overview.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_dashboard_repository.dart';
import '../domain/dashboard_models.dart';

final dashboardRangeProvider =
    NotifierProvider<DashboardRangeController, DashboardRange>(
      DashboardRangeController.new,
    );

class DashboardRangeController extends Notifier<DashboardRange> {
  @override
  DashboardRange build() => DashboardRange.sevenDays;

  void select(DashboardRange range) => state = range;
}

final dashboardActivityCategoryProvider =
    NotifierProvider<
      DashboardActivityCategoryController,
      DemoActivityCategory?
    >(DashboardActivityCategoryController.new);

class DashboardActivityCategoryController
    extends Notifier<DemoActivityCategory?> {
  @override
  DemoActivityCategory? build() => null;

  void select(DemoActivityCategory? category) => state = category;
}

final dashboardSnapshotProvider = FutureProvider<DashboardSnapshot>((
  ref,
) async {
  final range = ref.watch(dashboardRangeProvider);
  final repository = ref.watch(dashboardRepositoryProvider);
  final snapshot = await repository.loadDashboard(range);
  final category = ref.watch(dashboardActivityCategoryProvider);
  final activities = await repository.filterActivities(range, category);
  return DashboardSnapshot(
    metrics: snapshot.metrics,
    trends: snapshot.trends,
    featureUsage: snapshot.featureUsage,
    activities: activities,
    systemStatus: snapshot.systemStatus,
  );
});
