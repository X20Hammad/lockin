// Simulated system monitoring and audit activity models.

import 'package:flutter/foundation.dart';

enum SimulatedSystemStatus { operational, degraded, unavailable }

@immutable
final class MonitoringServiceStatus {
  const MonitoringServiceStatus({
    required this.name,
    required this.status,
    required this.explanation,
    required this.lastChecked,
  });
  final String name;
  final SimulatedSystemStatus status;
  final String explanation;
  final DateTime lastChecked;
}

@immutable
final class MonitoringEvent {
  const MonitoringEvent({
    required this.timestamp,
    required this.title,
    required this.category,
  });
  final DateTime timestamp;
  final String title;
  final String category;
}

@immutable
final class MonitoringSnapshot {
  const MonitoringSnapshot({
    required this.services,
    required this.events,
    required this.incidents,
  });
  final List<MonitoringServiceStatus> services;
  final List<MonitoringEvent> events;
  final List<MonitoringEvent> incidents;
}

enum AuditCategory { users, content, challenges, reports, feedback }

@immutable
final class AuditEvent {
  const AuditEvent({
    required this.timestamp,
    required this.category,
    required this.actor,
    required this.action,
  });
  final DateTime timestamp;
  final AuditCategory category;
  final String actor;
  final String action;
}
