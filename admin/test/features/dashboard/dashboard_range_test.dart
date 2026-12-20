// Tests for dashboard range selection and labels.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/dashboard/domain/dashboard_models.dart';

void main() {
  test('range days and labels map correctly', () {
    expect(DashboardRange.sevenDays.days, 7);
    expect(DashboardRange.thirtyDays.days, 30);
    expect(DashboardRange.ninetyDays.days, 90);
    expect(DashboardRange.sevenDays.label, 'Last 7 days');
  });

  test('metrics expose trends and values', () {
    const metric = DashboardMetric(
      label: 'Tasks',
      value: 120,
      comparison: 4.5,
      iconName: 'tasks',
    );
    expect(metric.value, 120);
    expect(metric.comparison, 4.5);
  });
}
