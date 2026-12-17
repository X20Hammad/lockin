// Deterministic simulated monitoring and audit repository implementations.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/monitoring_models.dart';
import '../domain/monitoring_repository.dart';

final monitoringRepositoryProvider = Provider<MonitoringRepository>(
  (ref) => DemoMonitoringRepository(),
);

final auditRepositoryProvider = Provider<AuditRepository>(
  (ref) => DemoAuditRepository(),
);

final class DemoMonitoringRepository implements MonitoringRepository {
  var _refreshCount = 0;
  DateTime get _check =>
      DateTime.utc(2026, 12, 17, 12).add(Duration(minutes: _refreshCount));

  MonitoringSnapshot _snapshot() => MonitoringSnapshot(
    services: [
      MonitoringServiceStatus(
        name: 'Admin application',
        status: SimulatedSystemStatus.operational,
        explanation:
            'Simulated web shell and local demo providers are responsive.',
        lastChecked: _check,
      ),
      MonitoringServiceStatus(
        name: 'Authentication',
        status: SimulatedSystemStatus.operational,
        explanation: 'Simulated demo login is available; no real authentication backend exists.',
        lastChecked: _check,
      ),
      MonitoringServiceStatus(
        name: 'Database/backend',
        status: SimulatedSystemStatus.degraded,
        explanation: 'Simulated repository delay: demo data is in memory only.',
        lastChecked: _check,
      ),
      MonitoringServiceStatus(
        name: 'File storage',
        status: SimulatedSystemStatus.unavailable,
        explanation:
            'No demo storage service or real file backend is connected.',
        lastChecked: _check,
      ),
      MonitoringServiceStatus(
        name: 'Notifications',
        status: SimulatedSystemStatus.operational,
        explanation: 'Simulated local notification status only.',
        lastChecked: _check,
      ),
      MonitoringServiceStatus(
        name: 'External API integrations',
        status: SimulatedSystemStatus.degraded,
        explanation: 'Open Library is checked by the mobile app, not by this demo infrastructure monitor.',
        lastChecked: _check,
      ),
    ],
    events: [
      MonitoringEvent(
        timestamp: _check.subtract(const Duration(minutes: 8)),
        title: 'Demo provider refresh completed',
        category: 'System',
      ),
      MonitoringEvent(
        timestamp: _check.subtract(const Duration(minutes: 19)),
        title: 'No real backend connected',
        category: 'Configuration',
      ),
      MonitoringEvent(
        timestamp: _check.subtract(const Duration(hours: 1)),
        title: 'Open Library status remains external to this monitor',
        category: 'API',
      ),
    ],
    incidents: [
      MonitoringEvent(
        timestamp: _check.subtract(const Duration(hours: 3)),
        title: 'Simulated storage degradation: storage backend unavailable',
        category: 'Storage',
      ),
      MonitoringEvent(
        timestamp: _check.subtract(const Duration(days: 1)),
        title: 'Simulated database delay recovered',
        category: 'Backend',
      ),
    ],
  );

  @override
  Future<MonitoringSnapshot> load() async => _snapshot();

  @override
  Future<MonitoringSnapshot> refresh() async {
    _refreshCount++;
    return _snapshot();
  }
}

final class DemoAuditRepository implements AuditRepository {
  final List<AuditEvent> _items = [
    AuditEvent(
      timestamp: DateTime.utc(2026, 12, 17, 10),
      category: AuditCategory.feedback,
      actor: 'Zara Ali',
      action: 'Changed feedback FDB-1002 to Planned',
    ),
    AuditEvent(
      timestamp: DateTime.utc(2026, 12, 17, 9),
      category: AuditCategory.reports,
      actor: 'Mina Zafar',
      action: 'Moved report RPT-1001 to Under review',
    ),
    AuditEvent(
      timestamp: DateTime.utc(2026, 12, 17, 8),
      category: AuditCategory.challenges,
      actor: 'Zara Ali',
      action: 'Archived demo challenge CH-1003',
    ),
    AuditEvent(
      timestamp: DateTime.utc(2026, 12, 16, 18),
      category: AuditCategory.content,
      actor: 'Mina Zafar',
      action: 'Published demo content CNT-1002',
    ),
    AuditEvent(
      timestamp: DateTime.utc(2026, 12, 16, 16),
      category: AuditCategory.users,
      actor: 'Zara Ali',
      action: 'Updated demo status for USR-1002',
    ),
  ];

  @override
  Future<List<AuditEvent>> load() async => List.unmodifiable(_items);

  @override
  Future<List<AuditEvent>> search({
    required String query,
    AuditCategory? category,
  }) async {
    var result = List<AuditEvent>.of(_items);
    final needle = query.trim().toLowerCase();
    if (needle.isNotEmpty) {
      result = result
          .where(
            (item) =>
                item.actor.toLowerCase().contains(needle) ||
                item.action.toLowerCase().contains(needle),
          )
          .toList();
    }
    if (category != null) {
      result = result.where((item) => item.category == category).toList();
    }
    result.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return List.unmodifiable(result);
  }
}
