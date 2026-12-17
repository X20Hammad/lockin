// Tests for deterministic analytics ranges, calculations, and providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/analytics/application/analytics_providers.dart';
import 'package:lockin_admin/features/analytics/data/demo_analytics_repository.dart';
import 'package:lockin_admin/features/analytics/domain/analytics_models.dart';

void main() {
  test('date ranges expose exact labels and days', () {
    expect(AnalyticsRange.sevenDays.label, '7 days');
    expect(AnalyticsRange.twelveMonths.value, 365);
  });

  test('repository output changes deterministically by range', () async {
    final repository = DemoAnalyticsRepository();
    final week = await repository.load(AnalyticsRange.sevenDays);
    final year = await repository.load(AnalyticsRange.twelveMonths);
    expect(week.range, AnalyticsRange.sevenDays);
    expect(year.metrics.first.current, greaterThan(week.metrics.first.current));
  });

  test('percentage changes safely handle zero previous values', () {
    const zeroPrevious = AnalyticsMetric(
      label: 'Reports',
      description: 'Demo',
      current: 4,
      previous: 0,
    );
    expect(zeroPrevious.percentChange, 100);
  });

  test(
    'analytics snapshot contains engagement and moderation charts',
    () async {
      final repository = DemoAnalyticsRepository();
      final snapshot = await repository.load(AnalyticsRange.thirtyDays);
      expect(snapshot.featureUsage, isNotEmpty);
      expect(snapshot.reportCategories, isNotEmpty);
      expect(snapshot.feedbackCategories, isNotEmpty);
      expect(snapshot.challengeStatuses, isNotEmpty);
    },
  );

  test('analytics provider follows date-range state', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(analyticsRangeProvider.notifier)
        .setRange(AnalyticsRange.ninetyDays);
    final snapshot = await container.read(analyticsSnapshotProvider.future);
    expect(snapshot.range, AnalyticsRange.ninetyDays);
  });
}
