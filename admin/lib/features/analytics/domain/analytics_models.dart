// Deterministic admin analytics models and range definitions.

import 'package:flutter/foundation.dart';

enum AnalyticsRange { sevenDays, thirtyDays, ninetyDays, twelveMonths }

extension AnalyticsRangeDays on AnalyticsRange {
  int get value => switch (this) {
    AnalyticsRange.sevenDays => 7,
    AnalyticsRange.thirtyDays => 30,
    AnalyticsRange.ninetyDays => 90,
    AnalyticsRange.twelveMonths => 365,
  };
  String get label => switch (this) {
    AnalyticsRange.sevenDays => '7 days',
    AnalyticsRange.thirtyDays => '30 days',
    AnalyticsRange.ninetyDays => '90 days',
    AnalyticsRange.twelveMonths => '12 months',
  };
}

@immutable
final class AnalyticsMetric {
  const AnalyticsMetric({
    required this.label,
    required this.description,
    required this.current,
    required this.previous,
  });

  final String label;
  final String description;
  final int current;
  final int previous;

  double get percentChange {
    if (previous == 0) return current == 0 ? 0 : 100;
    return ((current - previous) / previous) * 100;
  }
}

@immutable
final class AnalyticsPoint {
  const AnalyticsPoint(this.label, this.value);
  final String label;
  final int value;
}

@immutable
final class AnalyticsCategoryPoint {
  const AnalyticsCategoryPoint(this.label, this.value);
  final String label;
  final int value;
}

@immutable
final class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    required this.range,
    required this.metrics,
    required this.registrations,
    required this.activeUsers,
    required this.taskCompletion,
    required this.habitActivity,
    required this.focusActivity,
    required this.featureUsage,
    required this.reportCategories,
    required this.reportPriorities,
    required this.reportStatuses,
    required this.feedbackCategories,
    required this.feedbackRatings,
    required this.contentPublication,
    required this.challengeStatuses,
  });

  final AnalyticsRange range;
  final List<AnalyticsMetric> metrics;
  final List<AnalyticsPoint> registrations;
  final List<AnalyticsPoint> activeUsers;
  final List<AnalyticsPoint> taskCompletion;
  final List<AnalyticsPoint> habitActivity;
  final List<AnalyticsPoint> focusActivity;
  final List<AnalyticsCategoryPoint> featureUsage;
  final List<AnalyticsCategoryPoint> reportCategories;
  final List<AnalyticsCategoryPoint> reportPriorities;
  final List<AnalyticsCategoryPoint> reportStatuses;
  final List<AnalyticsCategoryPoint> feedbackCategories;
  final List<AnalyticsCategoryPoint> feedbackRatings;
  final List<AnalyticsPoint> contentPublication;
  final List<AnalyticsCategoryPoint> challengeStatuses;
}
