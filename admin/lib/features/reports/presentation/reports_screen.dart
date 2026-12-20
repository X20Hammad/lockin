// Responsive demo report and feedback moderation screen.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/admin_auth_controller.dart';
import '../../auth/domain/admin_user.dart';
import '../../feedback/presentation/feedback_screen.dart';
import '../application/report_providers.dart';
import '../data/demo_report_repository.dart';
import '../domain/demo_report.dart';
import '../domain/report_actions.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminAuthControllerProvider).value?.user;
    final canView = DemoReportActions.canView(admin);
    final canManage = DemoReportActions.canManage(admin);
    return DefaultTabController(
      length: 2,
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Reports', icon: Icon(Icons.report_outlined)),
                Tab(text: 'Feedback', icon: Icon(Icons.feedback_outlined)),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  if (canView)
                    _ReportsView(
                      compact: constraints.maxWidth < 760,
                      canManage: canManage,
                    )
                  else
                    const Center(child: Text('No report access is available.')),
                  FeedbackScreen(
                    compact: constraints.maxWidth < 760,
                    canManage: canManage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportsView extends ConsumerWidget {
  const _ReportsView({required this.compact, required this.canManage});

  final bool compact;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(reportQueryProvider);
    final all = ref.watch(allDemoReportsProvider);
    final items = ref.watch(demoReportsProvider);
    final actor = ref.watch(adminAuthControllerProvider).value?.user;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        compact ? 16 : 24,
        12,
        compact ? 16 : 24,
        32,
      ),
      children: [
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DEMO DATA',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 4),
                Text('Fictional reports and local moderation operations only.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        all.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const Text('Demo report summary could not load.'),
          data: (values) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Metric('Total', '${values.length}'),
              _Metric(
                'Open',
                '${values.where((item) => item.status == DemoReportStatus.open).length}',
              ),
              _Metric(
                'Under review',
                '${values.where((item) => item.status == DemoReportStatus.underReview).length}',
              ),
              _Metric(
                'Resolved',
                '${values.where((item) => item.status == DemoReportStatus.resolved).length}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(
                  width: compact ? double.infinity : 300,
                  child: TextField(
                    onChanged: (value) =>
                        ref.read(reportQueryProvider.notifier).setQuery(value),
                    decoration: const InputDecoration(
                      labelText: 'Search reports',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                SizedBox(
                  width: compact ? double.infinity : 160,
                  child: DropdownButtonFormField<DemoReportPriority?>(
                    initialValue: query.priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: const [
                      DropdownMenuItem(
                        value: null,
                        child: Text('All priorities'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportPriority.low,
                        child: Text('Low'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportPriority.medium,
                        child: Text('Medium'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportPriority.high,
                        child: Text('High'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportPriority.critical,
                        child: Text('Critical'),
                      ),
                    ],
                    onChanged: (value) => ref
                        .read(reportQueryProvider.notifier)
                        .setPriority(value),
                  ),
                ),
                SizedBox(
                  width: compact ? double.infinity : 160,
                  child: DropdownButtonFormField<DemoReportStatus?>(
                    initialValue: query.status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(
                        value: null,
                        child: Text('All statuses'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportStatus.open,
                        child: Text('Open'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportStatus.underReview,
                        child: Text('Under review'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportStatus.resolved,
                        child: Text('Resolved'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportStatus.dismissed,
                        child: Text('Dismissed'),
                      ),
                    ],
                    onChanged: (value) =>
                        ref.read(reportQueryProvider.notifier).setStatus(value),
                  ),
                ),
                SizedBox(
                  width: compact ? double.infinity : 160,
                  child: DropdownButtonFormField<DemoReportCategory?>(
                    initialValue: query.category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: const [
                      DropdownMenuItem(
                        value: null,
                        child: Text('All categories'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportCategory.inappropriateContent,
                        child: Text('Inappropriate'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportCategory.userBehavior,
                        child: Text('User behavior'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportCategory.challengeIssue,
                        child: Text('Challenge'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportCategory.technicalProblem,
                        child: Text('Technical'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportCategory.spamOrAbuse,
                        child: Text('Spam'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportCategory.other,
                        child: Text('Other'),
                      ),
                    ],
                    onChanged: (value) => ref
                        .read(reportQueryProvider.notifier)
                        .setCategory(value),
                  ),
                ),
                SizedBox(
                  width: compact ? double.infinity : 150,
                  child: DropdownButtonFormField<DemoReportSort>(
                    initialValue: query.sort,
                    decoration: const InputDecoration(labelText: 'Sort'),
                    items: const [
                      DropdownMenuItem(
                        value: DemoReportSort.newest,
                        child: Text('Newest'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportSort.priority,
                        child: Text('Priority'),
                      ),
                      DropdownMenuItem(
                        value: DemoReportSort.status,
                        child: Text('Status'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(reportQueryProvider.notifier).setSort(value);
                      }
                    },
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      ref.read(reportQueryProvider.notifier).clear(),
                  icon: const Icon(Icons.clear_all),
                  label: const Text('Clear'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        items.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 80),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('Demo reports could not load.'),
            ),
          ),
          data: (values) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${values.length} report${values.length == 1 ? '' : 's'}'),
              const SizedBox(height: 8),
              if (values.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text('No demo reports match these filters.'),
                    ),
                  ),
                )
              else
                for (final report in values)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(
                          Icons.report_outlined,
                          color: _priorityColor(context, report.priority),
                        ),
                      ),
                      title: Text('${report.id} — ${report.title}'),
                      subtitle: Text(
                        '${_category(report.category)} · ${_priority(report.priority)} · ${_status(report.status)}',
                      ),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: 'View timeline',
                            onPressed: () => _details(context, report),
                            icon: const Icon(Icons.history),
                          ),
                          if (canManage)
                            IconButton(
                              tooltip: 'Manage report',
                              onPressed: actor == null
                                  ? null
                                  : () => _manage(context, ref, report, actor),
                              icon: const Icon(Icons.tune),
                            ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _manage(
    BuildContext context,
    WidgetRef ref,
    DemoReport report,
    AdminUser actor,
  ) async {
    var priority = report.priority;
    var status = report.status;
    var moderator = report.assignedModerator ?? 'Mina Zafar (MOD-3001)';
    final note = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Manage ${report.id}'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(report.description),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<DemoReportPriority>(
                    initialValue: priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: DemoReportPriority.values
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(_priority(value)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => priority = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<DemoReportStatus>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: DemoReportStatus.values
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(_status(value)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => status = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: moderator,
                    decoration: const InputDecoration(
                      labelText: 'Assigned moderator',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Mina Zafar (MOD-3001)',
                        child: Text('Mina Zafar'),
                      ),
                      DropdownMenuItem(
                        value: 'Zara Ali (ADM-2002)',
                        child: Text('Zara Ali'),
                      ),
                      DropdownMenuItem(
                        value: 'Lockin Demo Admin',
                        child: Text('Lockin Demo Admin'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => moderator = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: note,
                    minLines: 2,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Internal admin note',
                      helperText: 'Never shown to the submitting user.',
                    ),
                  ),
                  if (status == DemoReportStatus.resolved ||
                      status == DemoReportStatus.dismissed)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        '${status == DemoReportStatus.resolved ? 'Resolve' : 'Dismiss'} requires confirmation.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save demo changes'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !context.mounted) return;
    if (status == DemoReportStatus.resolved ||
        status == DemoReportStatus.dismissed) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            '${status == DemoReportStatus.resolved ? 'Resolve' : 'Dismiss'} ${report.id}?',
          ),
          content: const Text(
            'This updates fictional demo moderation data only.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Confirm'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    try {
      final repository = ref.read(reportRepositoryProvider);
      await repository.updatePriority(
        id: report.id,
        priority: priority,
        actor: actor,
      );
      await repository.updateStatus(
        id: report.id,
        status: status,
        actor: actor,
      );
      await repository.assign(
        id: report.id,
        moderator: moderator,
        actor: actor,
      );
      if (note.text.trim().isNotEmpty) {
        await repository.addNote(id: report.id, note: note.text, actor: actor);
      }
      if (!context.mounted) return;
      ref.invalidate(allDemoReportsProvider);
      ref.invalidate(demoReportsProvider);
      _feedback(context, 'Demo report updated.');
    } on Object catch (error) {
      if (context.mounted) _feedback(context, 'Report action failed: $error');
    }
  }

  Future<void> _details(BuildContext context, DemoReport report) async {
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${report.id} — ${report.title}'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report.description),
                const SizedBox(height: 12),
                Text('Reported by: ${report.reportingUser}'),
                if (report.reportedUser != null)
                  Text('Reported identity: ${report.reportedUser}'),
                if (report.relatedReference != null)
                  Text('Reference: ${report.relatedReference}'),
                Text('Submitted: ${_date(report.submissionDate)}'),
                Text('Assigned: ${report.assignedModerator ?? 'Unassigned'}'),
                const Divider(),
                const Text(
                  'Internal notes',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                if (report.internalNotes.isEmpty)
                  const Text('No internal notes.')
                else
                  for (final note in report.internalNotes) Text('• $note'),
                const Divider(),
                const Text(
                  'Activity timeline',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                for (final item in report.history) ...[
                  const SizedBox(height: 6),
                  Text(_date(item.timestamp)),
                  Text('${item.actor}: ${item.action}'),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 180,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(label),
          ],
        ),
      ),
    ),
  );
}

void _feedback(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String _date(DateTime value) {
  final local = value.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} '
      '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}

String _category(DemoReportCategory value) => switch (value) {
  DemoReportCategory.inappropriateContent => 'Inappropriate content',
  DemoReportCategory.userBehavior => 'User behavior',
  DemoReportCategory.challengeIssue => 'Challenge issue',
  DemoReportCategory.technicalProblem => 'Technical problem',
  DemoReportCategory.spamOrAbuse => 'Spam or abuse',
  DemoReportCategory.other => 'Other',
};

String _priority(DemoReportPriority value) => switch (value) {
  DemoReportPriority.low => 'Low',
  DemoReportPriority.medium => 'Medium',
  DemoReportPriority.high => 'High',
  DemoReportPriority.critical => 'Critical',
};

String _status(DemoReportStatus value) => switch (value) {
  DemoReportStatus.open => 'Open',
  DemoReportStatus.underReview => 'Under review',
  DemoReportStatus.resolved => 'Resolved',
  DemoReportStatus.dismissed => 'Dismissed',
};

Color _priorityColor(BuildContext context, DemoReportPriority priority) {
  final scheme = Theme.of(context).colorScheme;
  return switch (priority) {
    DemoReportPriority.low => scheme.primary,
    DemoReportPriority.medium => scheme.secondary,
    DemoReportPriority.high => Colors.orange,
    DemoReportPriority.critical => scheme.error,
  };
}
