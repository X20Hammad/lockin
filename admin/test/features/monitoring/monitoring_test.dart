// Tests for simulated monitoring refresh and audit filtering.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/monitoring/application/monitoring_providers.dart';
import 'package:lockin_admin/features/monitoring/data/demo_monitoring_repository.dart';
import 'package:lockin_admin/features/monitoring/domain/monitoring_models.dart';

void main() {
  test('monitoring repository exposes simulated service statuses', () async {
    final repository = DemoMonitoringRepository();
    final snapshot = await repository.load();
    expect(snapshot.services, hasLength(6));
    expect(snapshot.services.every((item) => item.name.isNotEmpty), isTrue);
  });

  test('manual refresh advances the simulated check time', () async {
    final repository = DemoMonitoringRepository();
    final before = await repository.load();
    final after = await repository.refresh();
    expect(
      after.services.first.lastChecked.isAfter(
        before.services.first.lastChecked,
      ),
      isTrue,
    );
  });

  test('audit filtering combines category and search', () async {
    final repository = DemoAuditRepository();
    final users = await repository.search(
      query: 'USR',
      category: AuditCategory.users,
    );
    expect(users, hasLength(1));
    expect(users.single.category, AuditCategory.users);
  });

  test('audit provider applies category filter', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(auditQueryProvider.notifier)
        .setCategory(AuditCategory.reports);
    final events = await container.read(auditEventsProvider.future);
    expect(
      events.every((item) => item.category == AuditCategory.reports),
      isTrue,
    );
  });
}
