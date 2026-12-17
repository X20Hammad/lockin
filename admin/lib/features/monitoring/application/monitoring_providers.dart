// Riverpod providers for simulated monitoring and activity audit.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_monitoring_repository.dart';
import '../domain/monitoring_models.dart';

final monitoringSnapshotProvider = FutureProvider<MonitoringSnapshot>(
  (ref) => ref.watch(monitoringRepositoryProvider).load(),
);

final auditQueryProvider = NotifierProvider<AuditQueryController, AuditQuery>(
  AuditQueryController.new,
);

final class AuditQuery {
  const AuditQuery({this.query = '', this.category});
  final String query;
  final AuditCategory? category;
  AuditQuery copyWith({
    String? query,
    AuditCategory? category,
    bool clearCategory = false,
  }) => AuditQuery(
    query: query ?? this.query,
    category: clearCategory ? null : (category ?? this.category),
  );
}

final class AuditQueryController extends Notifier<AuditQuery> {
  @override
  AuditQuery build() => const AuditQuery();
  void setQuery(String value) => state = state.copyWith(query: value);
  void setCategory(AuditCategory? value) =>
      state = state.copyWith(category: value, clearCategory: value == null);
  void clear() => state = const AuditQuery();
}

final auditEventsProvider = FutureProvider<List<AuditEvent>>((ref) async {
  final query = ref.watch(auditQueryProvider);
  return ref
      .watch(auditRepositoryProvider)
      .search(query: query.query, category: query.category);
});
