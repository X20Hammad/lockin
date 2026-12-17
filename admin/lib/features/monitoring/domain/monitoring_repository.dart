// Replaceable demo monitoring and audit repository contracts.

import 'monitoring_models.dart';

abstract interface class MonitoringRepository {
  Future<MonitoringSnapshot> load();
  Future<MonitoringSnapshot> refresh();
}

abstract interface class AuditRepository {
  Future<List<AuditEvent>> load();
  Future<List<AuditEvent>> search({
    required String query,
    AuditCategory? category,
  });
}
