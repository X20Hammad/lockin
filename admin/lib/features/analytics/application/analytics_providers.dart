// Riverpod providers for deterministic platform analytics.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_analytics_repository.dart';
import '../domain/analytics_models.dart';

final analyticsRangeProvider =
    NotifierProvider<AnalyticsRangeController, AnalyticsRange>(
      AnalyticsRangeController.new,
    );

final class AnalyticsRangeController extends Notifier<AnalyticsRange> {
  @override
  AnalyticsRange build() => AnalyticsRange.thirtyDays;
  void setRange(AnalyticsRange value) => state = value;
}

final analyticsSnapshotProvider = FutureProvider<AnalyticsSnapshot>((ref) {
  final range = ref.watch(analyticsRangeProvider);
  return ref.watch(analyticsRepositoryProvider).load(range);
});
