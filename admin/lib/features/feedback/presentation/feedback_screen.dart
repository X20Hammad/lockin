// Responsive demo feedback moderation view.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/admin_auth_controller.dart';
import '../../auth/domain/admin_user.dart';
import '../application/feedback_providers.dart';
import '../data/demo_feedback_repository.dart';
import '../domain/demo_feedback.dart';

class FeedbackScreen extends ConsumerWidget {
  const FeedbackScreen({
    required this.compact,
    required this.canManage,
    super.key,
  });

  final bool compact;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(feedbackQueryProvider);
    final all = ref.watch(allDemoFeedbackProvider);
    final items = ref.watch(demoFeedbackProvider);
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
                  'DEMO FEEDBACK',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 4),
                Text(
                  'Fictional submissions and internal administrative labels only.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        all.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const Text('Demo feedback summary could not load.'),
          data: (values) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Metric('Total', '${values.length}'),
              _Metric('Average rating', _average(values)),
              _Metric(
                'Suggestions',
                '${values.where((item) => item.category == DemoFeedbackCategory.featureSuggestion).length}',
              ),
              _Metric(
                'Recurring patterns',
                '${values.where((item) => item.category == DemoFeedbackCategory.featureSuggestion).length >= 2 ? 1 : 0}',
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
                    onChanged: (value) => ref
                        .read(feedbackQueryProvider.notifier)
                        .setQuery(value),
                    decoration: const InputDecoration(
                      labelText: 'Search feedback',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                SizedBox(
                  width: compact ? double.infinity : 190,
                  child: DropdownButtonFormField<DemoFeedbackCategory?>(
                    initialValue: query.category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: const [
                      DropdownMenuItem(
                        value: null,
                        child: Text('All categories'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackCategory.general,
                        child: Text('General'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackCategory.featureSuggestion,
                        child: Text('Feature suggestion'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackCategory.bugReport,
                        child: Text('Bug report'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackCategory.appExperience,
                        child: Text('App experience'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackCategory.other,
                        child: Text('Other'),
                      ),
                    ],
                    onChanged: (value) => ref
                        .read(feedbackQueryProvider.notifier)
                        .setCategory(value),
                  ),
                ),
                SizedBox(
                  width: compact ? double.infinity : 170,
                  child: DropdownButtonFormField<DemoFeedbackStatus?>(
                    initialValue: query.status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(
                        value: null,
                        child: Text('All statuses'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackStatus.newFeedback,
                        child: Text('New'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackStatus.reviewed,
                        child: Text('Reviewed'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackStatus.planned,
                        child: Text('Planned'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackStatus.implemented,
                        child: Text('Implemented'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackStatus.archived,
                        child: Text('Archived'),
                      ),
                    ],
                    onChanged: (value) => ref
                        .read(feedbackQueryProvider.notifier)
                        .setStatus(value),
                  ),
                ),
                SizedBox(
                  width: compact ? double.infinity : 150,
                  child: DropdownButtonFormField<DemoFeedbackSort>(
                    initialValue: query.sort,
                    decoration: const InputDecoration(labelText: 'Sort'),
                    items: const [
                      DropdownMenuItem(
                        value: DemoFeedbackSort.newest,
                        child: Text('Newest'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackSort.rating,
                        child: Text('Rating'),
                      ),
                      DropdownMenuItem(
                        value: DemoFeedbackSort.status,
                        child: Text('Status'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(feedbackQueryProvider.notifier).setSort(value);
                      }
                    },
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      ref.read(feedbackQueryProvider.notifier).clear(),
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
              child: Text('Demo feedback could not load.'),
            ),
          ),
          data: (values) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${values.length} feedback item${values.length == 1 ? '' : 's'}',
              ),
              const SizedBox(height: 8),
              if (values.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text('No demo feedback matches these filters.'),
                    ),
                  ),
                )
              else
                for (final item in values)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: item.rating == null
                            ? const Icon(Icons.feedback_outlined)
                            : Text('${item.rating}'),
                      ),
                      title: Text('${item.id} — ${item.title}'),
                      subtitle: Text(
                        '${_category(item.category)} · ${_status(item.status)}',
                      ),
                      trailing: canManage
                          ? IconButton(
                              tooltip: 'Manage feedback',
                              onPressed: actor == null
                                  ? null
                                  : () => _manage(context, ref, item, actor),
                              icon: const Icon(Icons.tune),
                            )
                          : IconButton(
                              tooltip: 'View feedback',
                              onPressed: () => _details(context, item),
                              icon: const Icon(Icons.visibility_outlined),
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
    DemoFeedback item,
    AdminUser actor,
  ) async {
    var status = item.status;
    final note = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Manage ${item.id}'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(item.message),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<DemoFeedbackStatus>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: DemoFeedbackStatus.values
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
                  TextField(
                    controller: note,
                    minLines: 2,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Internal admin note',
                      helperText: 'Never shown to the submitting user.',
                    ),
                  ),
                  if (item.internalNotes.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Existing internal notes',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    for (final existing in item.internalNotes)
                      Text('• $existing'),
                  ],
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
    try {
      final repository = ref.read(feedbackRepositoryProvider);
      await repository.updateStatus(id: item.id, status: status, actor: actor);
      if (note.text.trim().isNotEmpty) {
        await repository.addNote(id: item.id, note: note.text, actor: actor);
      }
      if (!context.mounted) return;
      ref.invalidate(allDemoFeedbackProvider);
      ref.invalidate(demoFeedbackProvider);
      _feedback(context, 'Demo feedback updated.');
    } on Object catch (error) {
      if (context.mounted) _feedback(context, 'Feedback action failed: $error');
    }
  }

  Future<void> _details(BuildContext context, DemoFeedback item) async {
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${item.id} — ${item.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.message),
            const SizedBox(height: 12),
            Text('Submitted by: ${item.submittingUser}'),
            Text('Submitted: ${_date(item.submissionDate)}'),
            Text('Rating: ${item.rating?.toString() ?? 'Not supplied'}'),
            Text('Status: ${_status(item.status)}'),
          ],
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

String _average(List<DemoFeedback> values) {
  final ratings = values
      .where((item) => item.rating != null)
      .map((item) => item.rating!);
  if (ratings.isEmpty) return 'N/A';
  return '${(ratings.reduce((a, b) => a + b) / ratings.length).toStringAsFixed(1)} / 5';
}

String _date(DateTime value) {
  final local = value.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
}

String _category(DemoFeedbackCategory value) => switch (value) {
  DemoFeedbackCategory.general => 'General',
  DemoFeedbackCategory.featureSuggestion => 'Feature suggestion',
  DemoFeedbackCategory.bugReport => 'Bug report',
  DemoFeedbackCategory.appExperience => 'App experience',
  DemoFeedbackCategory.other => 'Other',
};

String _status(DemoFeedbackStatus value) => switch (value) {
  DemoFeedbackStatus.newFeedback => 'New',
  DemoFeedbackStatus.reviewed => 'Reviewed',
  DemoFeedbackStatus.planned => 'Planned',
  DemoFeedbackStatus.implemented => 'Implemented',
  DemoFeedbackStatus.archived => 'Archived',
};
