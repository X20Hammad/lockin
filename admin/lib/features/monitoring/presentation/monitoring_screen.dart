// Responsive simulated system monitoring and activity audit screen.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/monitoring_providers.dart';
import '../data/demo_monitoring_repository.dart';
import '../domain/monitoring_models.dart';

class MonitoringScreen extends ConsumerWidget {
  const MonitoringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(monitoringSnapshotProvider);
    final auditQuery = ref.watch(auditQueryProvider);
    final audit = ref.watch(auditEventsProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        return snapshot.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('Simulated monitoring could not load.')),
          data: (data) => ListView(
            padding: EdgeInsets.fromLTRB(
              compact ? 16 : 24,
              12,
              compact ? 16 : 24,
              32,
            ),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SIMULATED SYSTEM STATUS',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'No real infrastructure, uptime, latency, CPU, or memory data is connected.',
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final next = await ref
                              .read(monitoringRepositoryProvider)
                              .refresh();
                          ref.invalidate(monitoringSnapshotProvider);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Simulated check refreshed at ${_date(next.services.first.lastChecked)}',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final service in data.services)
                    SizedBox(
                      width: compact ? double.infinity : 260,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Chip(
                                label: Text(_status(service.status)),
                                side: BorderSide(
                                  color: _statusColor(context, service.status),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(service.explanation),
                              const SizedBox(height: 8),
                              Text(
                                'Simulated check: ${_date(service.lastChecked)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Recent system events',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final event in data.events)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.event_note_outlined),
                    title: Text(event.title),
                    subtitle: Text(
                      '${event.category} · ${_date(event.timestamp)}',
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                'Simulated incident history',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final incident in data.incidents)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.warning_amber_outlined),
                    title: Text(incident.title),
                    subtitle: Text(
                      '${incident.category} · ${_date(incident.timestamp)}',
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Text(
                'Administrative activity history',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SizedBox(
                        width: compact ? double.infinity : 280,
                        child: TextField(
                          onChanged: (value) => ref
                              .read(auditQueryProvider.notifier)
                              .setQuery(value),
                          decoration: const InputDecoration(
                            labelText: 'Search action or administrator',
                            prefixIcon: Icon(Icons.search),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: compact ? double.infinity : 180,
                        child: DropdownButtonFormField<AuditCategory?>(
                          initialValue: auditQuery.category,
                          decoration: const InputDecoration(
                            labelText: 'Event category',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: null,
                              child: Text('All categories'),
                            ),
                            DropdownMenuItem(
                              value: AuditCategory.users,
                              child: Text('Users'),
                            ),
                            DropdownMenuItem(
                              value: AuditCategory.content,
                              child: Text('Content'),
                            ),
                            DropdownMenuItem(
                              value: AuditCategory.challenges,
                              child: Text('Challenges'),
                            ),
                            DropdownMenuItem(
                              value: AuditCategory.reports,
                              child: Text('Reports'),
                            ),
                            DropdownMenuItem(
                              value: AuditCategory.feedback,
                              child: Text('Feedback'),
                            ),
                          ],
                          onChanged: (value) => ref
                              .read(auditQueryProvider.notifier)
                              .setCategory(value),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            ref.read(auditQueryProvider.notifier).clear(),
                        icon: const Icon(Icons.clear_all),
                        label: const Text('Clear'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              audit.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) =>
                    const Text('Demo audit history could not load.'),
                data: (events) => Column(
                  children: [
                    if (events.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              'No administrative activity matches these filters.',
                            ),
                          ),
                        ),
                      )
                    else
                      for (final event in events)
                        Card(
                          child: ListTile(
                            leading: Icon(_auditIcon(event.category)),
                            title: Text(event.action),
                            subtitle: Text(
                              '${_auditCategory(event.category)} · ${event.actor} · ${_date(event.timestamp)}',
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _status(SimulatedSystemStatus status) => switch (status) {
    SimulatedSystemStatus.operational => 'Operational',
    SimulatedSystemStatus.degraded => 'Degraded',
    SimulatedSystemStatus.unavailable => 'Unavailable',
  };

  String _auditCategory(AuditCategory category) => switch (category) {
    AuditCategory.users => 'Users',
    AuditCategory.content => 'Content',
    AuditCategory.challenges => 'Challenges',
    AuditCategory.reports => 'Reports',
    AuditCategory.feedback => 'Feedback',
  };

  IconData _auditIcon(AuditCategory category) => switch (category) {
    AuditCategory.users => Icons.people_outline,
    AuditCategory.content => Icons.library_books_outlined,
    AuditCategory.challenges => Icons.emoji_events_outlined,
    AuditCategory.reports => Icons.report_gmailerrorred_outlined,
    AuditCategory.feedback => Icons.feedback_outlined,
  };

  Color _statusColor(BuildContext context, SimulatedSystemStatus status) {
    final scheme = Theme.of(context).colorScheme;
    return switch (status) {
      SimulatedSystemStatus.operational => scheme.primary,
      SimulatedSystemStatus.degraded => Colors.orange,
      SimulatedSystemStatus.unavailable => scheme.error,
    };
  }
}

String _date(DateTime value) {
  final local = value.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} '
      '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}
