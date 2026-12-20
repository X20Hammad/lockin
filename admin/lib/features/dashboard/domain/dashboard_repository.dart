// Repository boundary for future real or Firebase-backed platform data.

import 'dashboard_models.dart';

abstract interface class DashboardRepository {
  Future<DashboardSnapshot> loadDashboard(DashboardRange range);
  Future<List<DemoPlatformActivity>> filterActivities(
    DashboardRange range,
    DemoActivityCategory? category,
  );
}
