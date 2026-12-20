// Platform overview models for demo and future repository implementations.

import 'package:flutter/foundation.dart';

enum DashboardRange { sevenDays, thirtyDays, ninetyDays }

extension DashboardRangeDetails on DashboardRange {
  int get days => switch (this) {
    DashboardRange.sevenDays => 7,
    DashboardRange.thirtyDays => 30,
    DashboardRange.ninetyDays => 90,
  };

  String get label => switch (this) {
    DashboardRange.sevenDays => 'Last 7 days',
    DashboardRange.thirtyDays => 'Last 30 days',
    DashboardRange.ninetyDays => 'Last 90 days',
  };
}

@immutable
final class DashboardMetric {
  const DashboardMetric({
    required this.label,
    required this.value,
    required this.comparison,
    required this.iconName,
  });

  final String label;
  final int value;
  final double comparison;
  final String iconName;
}

@immutable
final class DashboardTrendPoint {
  const DashboardTrendPoint({
    required this.label,
    required this.users,
    required this.activeUsers,
  });

  final String label;
  final int users;
  final int activeUsers;
}

@immutable
final class FeatureUsage {
  const FeatureUsage({required this.label, required this.value});

  final String label;
  final int value;
}

enum DemoActivityCategory {
  registration,
  task,
  habit,
  focus,
  achievement,
  challenge,
  study,
}

@immutable
final class DemoPlatformActivity {
  const DemoPlatformActivity({
    required this.id,
    required this.category,
    required this.description,
    required this.timestamp,
  });

  final String id;
  final DemoActivityCategory category;
  final String description;
  final DateTime timestamp;
}

enum DemoSystemStatus { available, simulated, unavailable }

@immutable
final class DemoSystemItem {
  const DemoSystemItem({
    required this.name,
    required this.status,
    required this.detail,
  });

  final String name;
  final DemoSystemStatus status;
  final String detail;
}

@immutable
final class DashboardSnapshot {
  const DashboardSnapshot({
    required this.metrics,
    required this.trends,
    required this.featureUsage,
    required this.activities,
    required this.systemStatus,
  });

  final List<DashboardMetric> metrics;
  final List<DashboardTrendPoint> trends;
  final List<FeatureUsage> featureUsage;
  final List<DemoPlatformActivity> activities;
  final List<DemoSystemItem> systemStatus;
}
