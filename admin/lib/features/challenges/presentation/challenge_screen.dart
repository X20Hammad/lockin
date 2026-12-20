// Responsive demo challenge-management screen.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/admin_auth_controller.dart';
import '../application/challenge_providers.dart';
import '../data/demo_challenge_repository.dart';
import '../domain/challenge_actions.dart';
import '../domain/demo_challenge.dart';

class ChallengeScreen extends ConsumerWidget {
  const ChallengeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(challengeQueryProvider);
    final challenges = ref.watch(demoChallengesProvider);
    final auth = ref.watch(adminAuthControllerProvider).value;
    final canManage = DemoChallengeActions.canManage(auth?.user);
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
                      'DEMO CHALLENGES',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Fictional challenge definitions and participant counts.',
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (value) => ref
                          .read(challengeQueryProvider.notifier)
                          .setQuery(value),
                      decoration: const InputDecoration(
                        labelText: 'Search challenge',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          width: compact ? double.infinity : 180,
                          child:
                              DropdownButtonFormField<DemoChallengeCategory?>(
                                initialValue: query.category,
                                decoration: const InputDecoration(
                                  labelText: 'Category',
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text('All categories'),
                                  ),
                                  DropdownMenuItem(
                                    value: DemoChallengeCategory.tasks,
                                    child: Text('Tasks'),
                                  ),
                                  DropdownMenuItem(
                                    value: DemoChallengeCategory.habits,
                                    child: Text('Habits'),
                                  ),
                                  DropdownMenuItem(
                                    value: DemoChallengeCategory.focus,
                                    child: Text('Focus'),
                                  ),
                                  DropdownMenuItem(
                                    value: DemoChallengeCategory.study,
                                    child: Text('Study'),
                                  ),
                                  DropdownMenuItem(
                                    value: DemoChallengeCategory.accountability,
                                    child: Text('Accountability'),
                                  ),
                                ],
                                onChanged: (value) => ref
                                    .read(challengeQueryProvider.notifier)
                                    .setCategory(value),
                              ),
                        ),
                        SizedBox(
                          width: compact ? double.infinity : 170,
                          child: DropdownButtonFormField<DemoChallengeStatus?>(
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
                                value: DemoChallengeStatus.draft,
                                child: Text('Draft'),
                              ),
                              DropdownMenuItem(
                                value: DemoChallengeStatus.upcoming,
                                child: Text('Upcoming'),
                              ),
                              DropdownMenuItem(
                                value: DemoChallengeStatus.active,
                                child: Text('Active'),
                              ),
                              DropdownMenuItem(
                                value: DemoChallengeStatus.completed,
                                child: Text('Completed'),
                              ),
                              DropdownMenuItem(
                                value: DemoChallengeStatus.archived,
                                child: Text('Archived'),
                              ),
                            ],
                            onChanged: (value) => ref
                                .read(challengeQueryProvider.notifier)
                                .setStatus(value),
                          ),
                        ),
                        SizedBox(
                          width: compact ? double.infinity : 170,
                          child: DropdownButtonFormField<DemoChallengeSort>(
                            initialValue: query.sort,
                            decoration: const InputDecoration(
                              labelText: 'Sort',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: DemoChallengeSort.newest,
                                child: Text('Newest'),
                              ),
                              DropdownMenuItem(
                                value: DemoChallengeSort.title,
                                child: Text('Title'),
                              ),
                              DropdownMenuItem(
                                value: DemoChallengeSort.xp,
                                child: Text('XP reward'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                ref
                                    .read(challengeQueryProvider.notifier)
                                    .setSort(value);
                              }
                            },
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              ref.read(challengeQueryProvider.notifier).clear(),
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
            challenges.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 80),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => const Text('Demo challenges could not load.'),
              data: (values) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ChallengeStat(
                        label: 'Matching challenges',
                        value: '${values.length}',
                      ),
                      _ChallengeStat(
                        label: 'Active',
                        value:
                            '${values.where((item) => item.status == DemoChallengeStatus.active).length}',
                      ),
                      _ChallengeStat(
                        label: 'Fictional participants',
                        value:
                            '${values.fold<int>(0, (total, item) => total + item.participantCount)}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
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
                          label: const Text('New challenge'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (values.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            'No demo challenges match these filters.',
                          ),
                        ),
                      ),
                    )
                  else
                    for (final challenge in values)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.emoji_events_outlined),
                          ),
                          title: Text(challenge.name),
                          subtitle: Text(
                            '${_categoryLabel(challenge.category)} · ${_statusLabel(challenge.status)} · ${_dateLabel(challenge.startAt)} – ${_dateLabel(challenge.endAt)} · ${challenge.durationDays} days · ${challenge.xpReward} XP',
                          ),
                          trailing: canManage
                              ? PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    if (value == 'view') {
                                      await _details(context, challenge);
                                    } else if (value == 'edit') {
                                      await _openEditor(
                                        context,
                                        ref,
                                        challenge,
                                      );
                                    } else if (value == 'duplicate') {
                                      await _performMutation(
                                        context,
                                        ref,
                                        () async {
                                          await ref
                                              .read(challengeRepositoryProvider)
                                              .duplicate(challenge.id);
                                        },
                                        'Challenge duplicated as a draft.',
                                      );
                                    } else if (value == 'archive') {
                                      await _archive(context, ref, challenge);
                                    } else if (value == 'delete') {
                                      await _delete(context, ref, challenge);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'view',
                                      child: Text('View details'),
                                    ),
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'duplicate',
                                      child: Text('Duplicate'),
                                    ),
                                    PopupMenuItem(
                                      value: 'archive',
                                      child: Text('Archive'),
                                    ),
                                    PopupMenuItem(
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

  Future<void> _details(BuildContext context, DemoChallenge challenge) async {
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(challenge.name),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(challenge.description),
              const SizedBox(height: 12),
              Text('ID: ${challenge.id}'),
              Text('Category: ${_categoryLabel(challenge.category)}'),
              Text('Difficulty: ${challenge.difficulty.name}'),
              Text('Type: ${challenge.type.name}'),
              Text('Duration: ${challenge.durationDays} days'),
              Text(
                'Dates: ${_dateLabel(challenge.startAt)} – ${_dateLabel(challenge.endAt)}',
              ),
              Text('XP: ${challenge.xpReward}'),
              Text('Status: ${_statusLabel(challenge.status)}'),
              Text('Demo participants: ${challenge.participantCount}'),
            ],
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

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref,
    DemoChallenge? existing,
  ) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final description = TextEditingController(
      text: existing?.description ?? '',
    );
    final duration = TextEditingController(
      text: '${existing?.durationDays ?? 7}',
    );
    final xp = TextEditingController(text: '${existing?.xpReward ?? 100}');
    var category = existing?.category ?? DemoChallengeCategory.tasks;
    var difficulty = existing?.difficulty ?? DemoChallengeDifficulty.easy;
    var type = existing?.type ?? DemoChallengeType.weekly;
    var status = existing?.status ?? DemoChallengeStatus.draft;
    var start = existing?.startAt ?? DateTime.now().toUtc();
    var end = existing?.endAt ?? start.add(const Duration(days: 6));
    final formKey = GlobalKey<FormState>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Create demo challenge' : 'Edit demo challenge',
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
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'Challenge name',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter a name.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: description,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                      minLines: 3,
                      maxLines: 6,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter a description.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<DemoChallengeCategory>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: const [
                        DropdownMenuItem(
                          value: DemoChallengeCategory.tasks,
                          child: Text('Tasks'),
                        ),
                        DropdownMenuItem(
                          value: DemoChallengeCategory.habits,
                          child: Text('Habits'),
                        ),
                        DropdownMenuItem(
                          value: DemoChallengeCategory.focus,
                          child: Text('Focus'),
                        ),
                        DropdownMenuItem(
                          value: DemoChallengeCategory.study,
                          child: Text('Study'),
                        ),
                        DropdownMenuItem(
                          value: DemoChallengeCategory.accountability,
                          child: Text('Accountability'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => category = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child:
                              DropdownButtonFormField<DemoChallengeDifficulty>(
                                initialValue: difficulty,
                                decoration: const InputDecoration(
                                  labelText: 'Difficulty',
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: DemoChallengeDifficulty.easy,
                                    child: Text('Easy'),
                                  ),
                                  DropdownMenuItem(
                                    value: DemoChallengeDifficulty.medium,
                                    child: Text('Medium'),
                                  ),
                                  DropdownMenuItem(
                                    value: DemoChallengeDifficulty.hard,
                                    child: Text('Hard'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setDialogState(() => difficulty = value);
                                  }
                                },
                              ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<DemoChallengeType>(
                            initialValue: type,
                            decoration: const InputDecoration(
                              labelText: 'Type',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: DemoChallengeType.daily,
                                child: Text('Daily'),
                              ),
                              DropdownMenuItem(
                                value: DemoChallengeType.weekly,
                                child: Text('Weekly'),
                              ),
                              DropdownMenuItem(
                                value: DemoChallengeType.custom,
                                child: Text('Custom'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() => type = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: duration,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Duration days',
                            ),
                            validator: (value) {
                              final parsed = int.tryParse(value ?? '');
                              if (parsed == null || parsed < 1) {
                                return 'Use at least 1 day.';
                              }
                              return parsed != _inclusiveDuration(start, end)
                                  ? 'Duration must match the selected dates.'
                                  : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: xp,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'XP reward',
                            ),
                            validator: (value) {
                              final parsed = int.tryParse(value ?? '');
                              return parsed == null || parsed < 1
                                  ? 'Use at least 1 XP.'
                                  : null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<DemoChallengeStatus>(
                      initialValue: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const [
                        DropdownMenuItem(
                          value: DemoChallengeStatus.draft,
                          child: Text('Draft'),
                        ),
                        DropdownMenuItem(
                          value: DemoChallengeStatus.upcoming,
                          child: Text('Upcoming'),
                        ),
                        DropdownMenuItem(
                          value: DemoChallengeStatus.active,
                          child: Text('Active'),
                        ),
                        DropdownMenuItem(
                          value: DemoChallengeStatus.completed,
                          child: Text('Completed'),
                        ),
                        DropdownMenuItem(
                          value: DemoChallengeStatus.archived,
                          child: Text('Archived'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) setDialogState(() => status = value);
                      },
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: start,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            start = _utcDate(picked);
                            if (end.isBefore(start)) end = start;
                            duration.text = '${_inclusiveDuration(start, end)}';
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text('Start: ${_dateLabel(start)}'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: end,
                          firstDate: start,
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            end = _utcDate(picked);
                            duration.text = '${_inclusiveDuration(start, end)}';
                          });
                        }
                      },
                      icon: const Icon(Icons.event),
                      label: Text('End: ${_dateLabel(end)}'),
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
    if (confirmed != true || !context.mounted) return;
    try {
      final parsedDuration = int.parse(duration.text);
      final parsedXp = int.parse(xp.text);
      final repository = ref.read(challengeRepositoryProvider);
      if (existing == null) {
        await repository.create(
          DemoChallenge(
            id: 'CH-${DateTime.now().microsecondsSinceEpoch}',
            name: name.text.trim(),
            description: description.text.trim(),
            category: category,
            difficulty: difficulty,
            type: type,
            durationDays: parsedDuration,
            xpReward: parsedXp,
            startAt: start,
            endAt: end,
            status: status,
            participantCount: 0,
          ),
        );
      } else {
        await repository.update(
          existing.copyWith(
            name: name.text.trim(),
            description: description.text.trim(),
            category: category,
            difficulty: difficulty,
            type: type,
            durationDays: parsedDuration,
            xpReward: parsedXp,
            startAt: start,
            endAt: end,
            status: status,
          ),
        );
      }
      if (!context.mounted) return;
      ref.invalidate(demoChallengesProvider);
      _showFeedback(
        context,
        existing == null
            ? 'Demo challenge created in this session.'
            : 'Demo challenge updated in this session.',
      );
    } on Object catch (error) {
      if (context.mounted) {
        _showFeedback(context, 'Could not save demo challenge: $error');
      }
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    DemoChallenge challenge,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete demo challenge'),
        content: Text('Delete "${challenge.name}" from this demo session?'),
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
    await _performMutation(
      context,
      ref,
      () => ref.read(challengeRepositoryProvider).delete(challenge.id),
      'Demo challenge deleted from this session.',
    );
  }

  Future<void> _archive(
    BuildContext context,
    WidgetRef ref,
    DemoChallenge challenge,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Archive demo challenge'),
        content: Text('Archive "${challenge.name}" in this demo session?'),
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
    await _performMutation(context, ref, () async {
      await ref
          .read(challengeRepositoryProvider)
          .update(challenge.copyWith(status: DemoChallengeStatus.archived));
    }, 'Challenge archived in this session.');
  }

  Future<void> _performMutation(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() mutation,
    String successMessage,
  ) async {
    try {
      await mutation();
      if (!context.mounted) return;
      ref.invalidate(demoChallengesProvider);
      _showFeedback(context, successMessage);
    } on Object catch (error) {
      if (context.mounted) {
        _showFeedback(context, 'Demo challenge action failed: $error');
      }
    }
  }
}

class _ChallengeStat extends StatelessWidget {
  const _ChallengeStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 190,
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

void _showFeedback(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

DateTime _utcDate(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

int _inclusiveDuration(DateTime start, DateTime end) =>
    _utcDate(end).difference(_utcDate(start)).inDays + 1;

String _categoryLabel(DemoChallengeCategory category) => switch (category) {
  DemoChallengeCategory.tasks => 'Tasks',
  DemoChallengeCategory.habits => 'Habits',
  DemoChallengeCategory.focus => 'Focus',
  DemoChallengeCategory.study => 'Study',
  DemoChallengeCategory.accountability => 'Accountability',
};

String _statusLabel(DemoChallengeStatus status) => switch (status) {
  DemoChallengeStatus.draft => 'Draft',
  DemoChallengeStatus.upcoming => 'Upcoming',
  DemoChallengeStatus.active => 'Active',
  DemoChallengeStatus.completed => 'Completed',
  DemoChallengeStatus.archived => 'Archived',
};

String _dateLabel(DateTime value) {
  return '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
