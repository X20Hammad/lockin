// Local-first accountability dashboard for groups and challenges.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../gamification/data/gamification_service.dart';
import '../application/accountability_providers.dart';
import '../data/drift_accountability_repository.dart';
import '../domain/accountability_models.dart';

class AccountabilityScreen extends ConsumerWidget {
  const AccountabilityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(accountabilityGroupsProvider);
    final challenges = ref.watch(accountabilityChallengesProvider);
    final gamification = ref.watch(gamificationSnapshotProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Local accountability'), Text('Groups')],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateGroup(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New group'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacing16,
          AppConstants.spacing8,
          AppConstants.spacing16,
          100,
        ),
        children: [
          LockinPanel(
            accent: true,
            child: const Text(
              'Groups and members are managed locally on this device. No participant data is synchronized or shared with real users until a cloud backend is connected.',
            ),
          ),
          gamification.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (snapshot) => Padding(
              padding: const EdgeInsets.only(top: AppConstants.spacing16),
              child: LockinPanel(
                child: Row(
                  children: [
                    Icon(
                      Icons.bolt,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(width: AppConstants.spacing12),
                    Expanded(
                      child: Text(
                        'Personal contribution: Level ${snapshot.level.level} · ${snapshot.level.totalXp} XP',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const LockinSectionHeading(
            title: 'Active groups',
            eyebrow: 'Accountability',
          ),
          groups.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Text('Could not load local groups.'),
            data: (items) => items.isEmpty
                ? const Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppConstants.spacing16),
                      child: Text(
                        'Create a local accountability group to organize shared goals.',
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (final group in items) _GroupCard(group: group),
                    ],
                  ),
          ),
          const LockinSectionHeading(title: 'Challenges', eyebrow: 'Progress'),
          challenges.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Text('Could not calculate challenges.'),
            data: (items) => items.isEmpty
                ? const Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppConstants.spacing16),
                      child: Text('No challenges have been created yet.'),
                    ),
                  )
                : Column(
                    children: [
                      for (final item in items) _ChallengeCard(progress: item),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateGroup(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final description = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create local group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Group name'),
              maxLength: 60,
            ),
            TextField(
              controller: description,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
              maxLength: 160,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (result != true) return;
    try {
      await ref
          .read(accountabilityRepositoryProvider)
          .createGroup(name: name.text, description: description.text);
    } on ArgumentError catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message.toString())));
      }
    }
  }
}

class _GroupCard extends ConsumerWidget {
  const _GroupCard({required this.group});

  final AccountabilityGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref
        .watch(accountabilityRepositoryProvider)
        .watchMembers(group.id);
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.groups_outlined),
        title: Text(group.name),
        subtitle: Text(group.description ?? 'Local accountability group'),
        children: [
          StreamBuilder<List<AccountabilityMember>>(
            stream: members,
            builder: (context, snapshot) {
              final items = snapshot.data ?? const <AccountabilityMember>[];
              return Column(
                children: [
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(AppConstants.spacing16),
                      child: Text('No local member labels added.'),
                    ),
                  for (final member in items)
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: Text(member.displayName),
                      subtitle: Text(member.role),
                      trailing: IconButton(
                        tooltip: 'Remove member',
                        onPressed: () => ref
                            .read(accountabilityRepositoryProvider)
                            .removeMember(member.id),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton.icon(
                          onPressed: () => _showAddMember(context, ref, group),
                          icon: const Icon(Icons.person_add_outlined),
                          label: const Text('Add member label'),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showAddChallenge(context, ref, group),
                        icon: const Icon(Icons.flag_outlined),
                        label: const Text('Challenge'),
                      ),
                      IconButton(
                        tooltip: 'Delete group',
                        onPressed: () => _deleteGroup(context, ref, group),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showAddMember(
    BuildContext context,
    WidgetRef ref,
    AccountabilityGroup group,
  ) async {
    final name = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add local member label'),
        content: TextField(
          controller: name,
          decoration: const InputDecoration(
            labelText: 'Name or accountability label',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (result == true) {
      try {
        await ref
            .read(accountabilityRepositoryProvider)
            .addMember(group.id, name.text);
      } on ArgumentError catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message.toString())));
        }
      }
    }
  }

  Future<void> _showAddChallenge(
    BuildContext context,
    WidgetRef ref,
    AccountabilityGroup group,
  ) async {
    final title = TextEditingController();
    final description = TextEditingController();
    final target = TextEditingController(text: '10');
    ChallengeMetric metric = ChallengeMetric.tasks;
    final now = DateTime.now();
    var start = now;
    var end = now.add(const Duration(days: 7));
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create challenge'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: description,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                DropdownButtonFormField<ChallengeMetric>(
                  initialValue: metric,
                  items: const [
                    DropdownMenuItem(
                      value: ChallengeMetric.tasks,
                      child: Text('Completed tasks'),
                    ),
                    DropdownMenuItem(
                      value: ChallengeMetric.habitDays,
                      child: Text('Completed habit days'),
                    ),
                    DropdownMenuItem(
                      value: ChallengeMetric.focusMinutes,
                      child: Text('Focus minutes'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => metric = value);
                    }
                  },
                ),
                TextField(
                  controller: target,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Target'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: start,
                      firstDate: now.subtract(const Duration(days: 365)),
                      lastDate: now.add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => start = picked);
                    }
                  },
                  child: Text(
                    'Start: ${start.year}-${start.month}-${start.day}',
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: end,
                      firstDate: start,
                      lastDate: now.add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => end = picked);
                    }
                  },
                  child: Text('End: ${end.year}-${end.month}-${end.day}'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
    if (result == true) {
      await ref
          .read(accountabilityRepositoryProvider)
          .createChallenge(
            groupId: group.id,
            title: title.text,
            description: description.text,
            metric: metric,
            target: int.tryParse(target.text) ?? 0,
            startDate: start,
            endDate: end,
          );
    }
  }

  Future<void> _deleteGroup(
    BuildContext context,
    WidgetRef ref,
    AccountabilityGroup group,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete local group?'),
        content: const Text(
          'Members and challenges in this group will also be deleted.',
        ),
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
    if (confirmed == true) {
      await ref.read(accountabilityRepositoryProvider).deleteGroup(group.id);
    }
  }
}

class _ChallengeCard extends ConsumerWidget {
  const _ChallengeCard({required this.progress});

  final AccountabilityChallengeProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challenge = progress.challenge;
    final metricLabel = switch (challenge.metric) {
      ChallengeMetric.tasks => 'tasks',
      ChallengeMetric.habitDays => 'habit days',
      ChallengeMetric.focusMinutes => 'focus minutes',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    challenge.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(progress.completed ? 'Complete' : 'Active'),
              ],
            ),
            if (challenge.description.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacing4),
              Text(challenge.description),
            ],
            const SizedBox(height: AppConstants.spacing12),
            LinearProgressIndicator(value: progress.progress),
            const SizedBox(height: AppConstants.spacing8),
            Text(
              '${progress.current} / ${challenge.target} $metricLabel'
              '${progress.completed ? ' · Complete' : ''}',
            ),
            Text(
              '${challenge.startDate.toLocal().year}-${challenge.startDate.toLocal().month}-${challenge.startDate.toLocal().day}'
              ' – '
              '${challenge.endDate.toLocal().year}-${challenge.endDate.toLocal().month}-${challenge.endDate.toLocal().day}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
