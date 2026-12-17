// Tests for deterministic dashboard repository output.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/dashboard/data/demo_dashboard_repository.dart';
import 'package:lockin_admin/features/dashboard/domain/dashboard_models.dart';

void main() {
  const repository = DemoDashboardRepository();

  test('range changes metric and trend output deterministically', () async {
    final seven = await repository.loadDashboard(DashboardRange.sevenDays);
    final ninety = await repository.loadDashboard(DashboardRange.ninetyDays);
    expect(seven.metrics, isNotEmpty);
    expect(seventyDiffCheck(seven.metrics, ninety.metrics), isTrue);
    expect(seven.trends, hasLength(7));
    expect(ninety.trends, hasLength(12));
  });

  test('activity filtering returns only selected demo category', () async {
    final filtered = await repository.filterActivities(
      DashboardRange.thirtyDays,
      DemoActivityCategory.task,
    );
    expect(filtered, isNotEmpty);
    expect(
      filtered.every((item) => item.category == DemoActivityCategory.task),
      isTrue,
    );
  });

  test('dashboard contains simulated system status items', () async {
    final snapshot = await repository.loadDashboard(DashboardRange.thirtyDays);
    expect(snapshot.systemStatus, isNotEmpty);
    expect(
      snapshot.systemStatus.every((item) => item.detail.isNotEmpty),
      isTrue,
    );
  });
}

bool seventyDiffCheck(
  List<DashboardMetric> first,
  List<DashboardMetric> second,
) => first.first.value != second.first.value;
