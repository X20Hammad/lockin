// Demo content management screen.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/admin_auth_controller.dart';
import '../application/content_providers.dart';
import '../data/demo_content_repository.dart';
import '../domain/content_actions.dart';
import '../domain/demo_content.dart';

class ContentScreen extends ConsumerWidget {
  const ContentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(contentQueryProvider);
    final items = ref.watch(demoContentProvider);
    final auth = ref.watch(adminAuthControllerProvider).value;
    final canManage = DemoContentActions.canManage(auth?.user);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        return ListView(
          padding: EdgeInsets.fromLTRB(
            compact ? 16 : 24,
            8,
            compact ? 16 : 24,
            32,
          ),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DEMO CONTENT',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Announcements and app content are fictional and local to this session.',
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (value) => ref
                          .read(contentQueryProvider.notifier)
                          .setQuery(value),
                      decoration: const InputDecoration(
                        labelText: 'Search title or content',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          width: compact ? double.infinity : 190,
                          child: DropdownButtonFormField<DemoContentType?>(
                            initialValue: query.type,
                            decoration: const InputDecoration(
                              labelText: 'Content type',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: null,
                                child: Text('All types'),
                              ),
                              DropdownMenuItem(
                                value: DemoContentType.announcement,
                                child: Text('Announcement'),
                              ),
                              DropdownMenuItem(
                                value: DemoContentType.productivityTip,
                                child: Text('Productivity tip'),
                              ),
                              DropdownMenuItem(
                                value: DemoContentType.studyResource,
                                child: Text('Study resource'),
                              ),
                              DropdownMenuItem(
                                value: DemoContentType.motivationalMessage,
                                child: Text('Motivational'),
                              ),
                            ],
                            onChanged: (value) => ref
                                .read(contentQueryProvider.notifier)
                                .setType(value),
                          ),
                        ),
                        SizedBox(
                          width: compact ? double.infinity : 170,
                          child: DropdownButtonFormField<DemoContentStatus?>(
                            initialValue: query.status,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: null,
                                child: Text('All statuses'),
                              ),
                              DropdownMenuItem(
                                value: DemoContentStatus.draft,
                                child: Text('Draft'),
                              ),
                              DropdownMenuItem(
                                value: DemoContentStatus.published,
                                child: Text('Published'),
                              ),
                              DropdownMenuItem(
                                value: DemoContentStatus.archived,
                                child: Text('Archived'),
                              ),
                            ],
                            onChanged: (value) => ref
                                .read(contentQueryProvider.notifier)
                                .setStatus(value),
                          ),
                        ),
                        SizedBox(
                          width: compact ? double.infinity : 170,
                          child: DropdownButtonFormField<DemoContentSort>(
                            initialValue: query.sort,
                            decoration: const InputDecoration(
                              labelText: 'Sort',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: DemoContentSort.newest,
                                child: Text('Newest'),
                              ),
                              DropdownMenuItem(
                                value: DemoContentSort.title,
                                child: Text('Title'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                ref
                                    .read(contentQueryProvider.notifier)
                                    .setSort(value);
                              }
                            },
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              ref.read(contentQueryProvider.notifier).clear(),
                          icon: const Icon(Icons.clear_all),
                          label: const Text('Clear'),
                        ),
                      ],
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
              error: (_, _) => const Text('Demo content could not load.'),
              data: (values) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${values.length} result${values.length == 1 ? '' : 's'}',
                        ),
                      ),
                      if (canManage)
                        FilledButton.icon(
                          onPressed: () => _openEditor(context, ref, null),
                          icon: const Icon(Icons.add),
                          label: const Text('New content'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (values.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text('No demo content matches these filters.'),
                        ),
                      ),
                    )
                  else
                    for (final item in values)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(item.title),
                          subtitle: Text(
                            '${item.id} · ${_typeLabel(item.type)} · ${_statusLabel(item.status)} · Created ${_dateLabel(item.createdAt)}${item.scheduledAt == null ? '' : ' · Scheduled ${_dateLabel(item.scheduledAt!)}'}',
                          ),
                          trailing: canManage
                              ? PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    if (value == 'edit') {
                                      await _openEditor(context, ref, item);
                                    } else if (value == 'preview') {
                                      await _preview(context, item);
                                    } else if (value == 'publish') {
                                      await _setStatus(
                                        context,
                                        ref,
                                        item,
                                        DemoContentStatus.published,
                                      );
                                    } else if (value == 'draft') {
                                      await _setStatus(
                                        context,
                                        ref,
                                        item,
                                        DemoContentStatus.draft,
                                      );
                                    } else if (value == 'archive') {
                                      await _archive(context, ref, item);
                                    } else if (value == 'delete') {
                                      await _delete(context, ref, item);
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'preview',
                                      child: Text('Preview'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'publish',
                                      child: Text('Publish'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'draft',
                                      child: Text('Unpublish to draft'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'archive',
                                      child: Text('Archive'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref,
    DemoContentItem? existing,
  ) async {
    final title = TextEditingController(text: existing?.title ?? '');
    final body = TextEditingController(text: existing?.body ?? '');
    var type = existing?.type ?? DemoContentType.announcement;
    var status = existing?.status ?? DemoContentStatus.draft;
    var scheduledAt = existing?.scheduledAt;
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Create demo content' : 'Edit demo content',
          ),
          content: SizedBox(
            width: 620,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: title,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter a title.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: body,
                      decoration: const InputDecoration(
                        labelText: 'Description / body',
                      ),
                      minLines: 4,
                      maxLines: 8,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter content text.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<DemoContentType>(
                      initialValue: type,
                      decoration: const InputDecoration(
                        labelText: 'Content type',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: DemoContentType.announcement,
                          child: Text('Announcement'),
                        ),
                        DropdownMenuItem(
                          value: DemoContentType.productivityTip,
                          child: Text('Productivity tip'),
                        ),
                        DropdownMenuItem(
                          value: DemoContentType.studyResource,
                          child: Text('Study resource'),
                        ),
                        DropdownMenuItem(
                          value: DemoContentType.motivationalMessage,
                          child: Text('Motivational message'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => type = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<DemoContentStatus>(
                      initialValue: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const [
                        DropdownMenuItem(
                          value: DemoContentStatus.draft,
                          child: Text('Draft'),
                        ),
                        DropdownMenuItem(
                          value: DemoContentStatus.published,
                          child: Text('Published'),
                        ),
                        DropdownMenuItem(
                          value: DemoContentStatus.archived,
                          child: Text('Archived'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => status = value);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: scheduledAt ?? DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2035),
                              );
                              if (picked != null) {
                                setDialogState(
                                  () => scheduledAt = DateTime.utc(
                                    picked.year,
                                    picked.month,
                                    picked.day,
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.schedule),
                            label: Text(
                              scheduledAt == null
                                  ? 'Set scheduled date'
                                  : 'Scheduled: ${_dateLabel(scheduledAt!)}',
                            ),
                          ),
                          if (scheduledAt != null)
                            TextButton(
                              onPressed: () =>
                                  setDialogState(() => scheduledAt = null),
                              child: const Text('Clear'),
                            ),
                        ],
                      ),
                    ),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Demo metadata only; this does not schedule delivery.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() == true) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: Text(existing == null ? 'Create' : 'Save'),
            ),
          ],
        ),
      ),
    );
    if (result != true || !context.mounted) return;
    try {
      final now = DateTime.now().toUtc();
      final repository = ref.read(contentRepositoryProvider);
      if (existing == null) {
        await repository.create(
          DemoContentItem(
            id: 'CNT-${now.microsecondsSinceEpoch}',
            title: title.text.trim(),
            body: body.text.trim(),
            type: type,
            status: status,
            createdAt: now,
            updatedAt: now,
            scheduledAt: scheduledAt,
          ),
        );
      } else {
        await repository.update(
          existing.copyWith(
            title: title.text.trim(),
            body: body.text.trim(),
            type: type,
            status: status,
            updatedAt: now,
            scheduledAt: scheduledAt,
            clearSchedule: scheduledAt == null,
          ),
        );
      }
      if (!context.mounted) return;
      ref.invalidate(demoContentProvider);
      _showFeedback(
        context,
        existing == null
            ? 'Demo content created in this session.'
            : 'Demo content updated in this session.',
      );
    } on Object catch (error) {
      if (context.mounted) {
        _showFeedback(context, 'Could not save demo content: $error');
      }
    }
  }

  Future<void> _preview(BuildContext context, DemoContentItem item) async {
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item.title),
        content: SingleChildScrollView(child: Text(item.body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close preview'),
          ),
        ],
      ),
    );
  }

  Future<void> _setStatus(
    BuildContext context,
    WidgetRef ref,
    DemoContentItem item,
    DemoContentStatus status,
  ) async {
    try {
      await ref
          .read(contentRepositoryProvider)
          .update(
            item.copyWith(status: status, updatedAt: DateTime.now().toUtc()),
          );
      ref.invalidate(demoContentProvider);
      if (context.mounted) {
        _showFeedback(context, 'Demo content status updated.');
      }
    } on Object catch (error) {
      if (context.mounted) {
        _showFeedback(context, 'Could not update demo content: $error');
      }
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    DemoContentItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete demo content'),
        content: Text('Delete "${item.title}" from this demo session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(contentRepositoryProvider).delete(item.id);
      if (!context.mounted) return;
      ref.invalidate(demoContentProvider);
      _showFeedback(context, 'Demo content deleted from this session.');
    } on Object catch (error) {
      if (context.mounted) {
        _showFeedback(context, 'Could not delete demo content: $error');
      }
    }
  }

  Future<void> _archive(
    BuildContext context,
    WidgetRef ref,
    DemoContentItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Archive demo content'),
        content: Text('Archive "${item.title}" in this demo session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _setStatus(context, ref, item, DemoContentStatus.archived);
  }
}

void _showFeedback(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String _dateLabel(DateTime value) {
  return '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}

String _typeLabel(DemoContentType type) => switch (type) {
  DemoContentType.announcement => 'Announcement',
  DemoContentType.productivityTip => 'Productivity tip',
  DemoContentType.studyResource => 'Study resource',
  DemoContentType.motivationalMessage => 'Motivational',
};

String _statusLabel(DemoContentStatus status) => switch (status) {
  DemoContentStatus.draft => 'Draft',
  DemoContentStatus.published => 'Published',
  DemoContentStatus.archived => 'Archived',
};
