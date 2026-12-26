// Flat Quiet Ledger accountability group, member, challenge, and list widgets.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/application/interaction_preferences.dart';
import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_layout.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../../../core/widgets/lockin_motion.dart';
import '../../data/drift_accountability_repository.dart';
import '../../domain/accountability_models.dart';

/// Hairline divider between flat accountability rows.
class AccountabilityHairline extends StatelessWidget {
  /// Creates a hairline divider.
  const AccountabilityHairline({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return SizedBox(
      height: LockinSpacing.hairline,
      child: ColoredBox(color: colors.border),
    );
  }
}

/// Local 72px-row skeleton shown while groups or challenges load.
class AccountabilitySectionSkeleton extends StatelessWidget {
  /// Creates a section loading skeleton.
  const AccountabilitySectionSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountabilityHairline(),
          for (var index = 0; index < 2; index++) ...[
            if (index > 0) const AccountabilityHairline(),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: LockinDimensions.habitRowMinHeight,
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: LockinSpacing.space3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.55,
                      child: LockinSkeleton(height: LockinSpacing.space4),
                    ),
                    SizedBox(height: LockinSpacing.space2),
                    FractionallySizedBox(
                      widthFactor: 0.8,
                      child: LockinSkeleton(height: LockinSpacing.space3),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const AccountabilityHairline(),
        ],
      ),
    );
  }
}

/// Flat expandable group row with member avatars, members, and group actions.
class AccountabilityGroupRow extends ConsumerStatefulWidget {
  /// Creates a group row.
  const AccountabilityGroupRow({super.key, required this.group});

  /// Group represented by this row.
  final AccountabilityGroup group;

  @override
  ConsumerState<AccountabilityGroupRow> createState() =>
      _AccountabilityGroupRowState();
}

class _AccountabilityGroupRowState
    extends ConsumerState<AccountabilityGroupRow> {
  bool _expanded = false;
  late final Stream<List<AccountabilityMember>> _members;

  @override
  void initState() {
    super.initState();
    _members = ref
        .read(accountabilityRepositoryProvider)
        .watchMembers(widget.group.id);
  }

  void _toggleExpanded(bool haptics) {
    lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final group = widget.group;
    final description = group.description ?? 'Local accountability group';

    return StreamBuilder<List<AccountabilityMember>>(
      stream: _members,
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <AccountabilityMember>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              container: true,
              button: true,
              expanded: _expanded,
              label: '${group.name}, $description',
              onTap: () => _toggleExpanded(haptics),
              child: ExcludeSemantics(
                child: InkWell(
                  onTap: () => _toggleExpanded(haptics),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: LockinDimensions.habitRowMinHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: LockinSpacing.space3,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  group.name,
                                  style: typography.bodyL.copyWith(
                                    color: colors.ink,
                                  ),
                                ),
                                const SizedBox(height: LockinSpacing.space1),
                                Text(
                                  description,
                                  style: typography.bodyS.copyWith(
                                    color: colors.inkSecondary,
                                  ),
                                ),
                                if (items.isNotEmpty) ...[
                                  const SizedBox(height: LockinSpacing.space2),
                                  Wrap(
                                    spacing: LockinSpacing.space2,
                                    runSpacing: LockinSpacing.space2,
                                    children: [
                                      for (final member in items)
                                        _MemberAvatar(
                                          displayName: member.displayName,
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: LockinSpacing.space2),
                          SizedBox(
                            width: LockinDimensions.touchTarget,
                            height: LockinDimensions.touchTarget,
                            child: Center(
                              child: AnimatedRotation(
                                turns: _expanded ? 0.25 : 0,
                                duration: lockinAnimationDuration(
                                  context,
                                  const Duration(milliseconds: 180),
                                ),
                                child: Icon(
                                  Icons.chevron_right,
                                  size: LockinDimensions.iconControl,
                                  color: colors.inkSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_expanded) ...[
              const AccountabilityHairline(),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: LockinSpacing.space3,
                  ),
                  child: Text(
                    'No local member labels added.',
                    style: typography.bodyM.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final member = items[index];
                    return _MemberRow(member: member, haptics: haptics);
                  },
                  separatorBuilder: (_, _) => const AccountabilityHairline(),
                ),
              const AccountabilityHairline(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: LockinSpacing.space1,
                ),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: LockinSpacing.space1,
                  runSpacing: LockinSpacing.space1,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.light,
                        );
                        _showAddMember(context, ref, group, haptics);
                      },
                      icon: const Icon(
                        Icons.person_add_outlined,
                        size: LockinDimensions.iconControl,
                      ),
                      label: const Text('Add member label'),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.light,
                        );
                        _showAddChallenge(context, ref, group, haptics);
                      },
                      icon: const Icon(
                        Icons.flag_outlined,
                        size: LockinDimensions.iconControl,
                      ),
                      label: const Text('Challenge'),
                    ),
                    IconButton(
                      tooltip: 'Delete group',
                      onPressed: () {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.selection,
                        );
                        _deleteGroup(context, ref, group, haptics);
                      },
                      icon: const Icon(
                        Icons.delete_outline,
                        size: LockinDimensions.iconNavigation,
                      ),
                      color: colors.danger,
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _showAddMember(
    BuildContext context,
    WidgetRef ref,
    AccountabilityGroup group,
    bool haptics,
  ) async {
    final name = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        constraints: const BoxConstraints(maxWidth: LockinLayout.formMaxWidth),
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
            onPressed: () {
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
              Navigator.pop(dialogContext, true);
            },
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
    bool haptics,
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
          scrollable: true,
          constraints: const BoxConstraints(
            maxWidth: LockinLayout.formMaxWidth,
          ),
          title: const Text('Create challenge'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: LockinSpacing.space3),
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: LockinSpacing.space3),
              DropdownButtonFormField<ChallengeMetric>(
                initialValue: metric,
                isExpanded: true,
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
              const SizedBox(height: LockinSpacing.space3),
              TextField(
                controller: target,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Target'),
              ),
              const SizedBox(height: LockinSpacing.space2),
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
                child: Text('Start: ${start.year}-${start.month}-${start.day}'),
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
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
                Navigator.pop(dialogContext, true);
              },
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
    bool haptics,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        constraints: const BoxConstraints(maxWidth: LockinLayout.formMaxWidth),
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
            onPressed: () {
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
              Navigator.pop(dialogContext, true);
            },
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

class _MemberRow extends ConsumerWidget {
  const _MemberRow({required this.member, required this.haptics});

  final AccountabilityMember member;
  final bool haptics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: LockinDimensions.settingRowMinHeight,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: _MemberAvatar(displayName: member.displayName),
              ),
              const SizedBox(width: LockinSpacing.space2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      member.displayName,
                      style: typography.bodyL.copyWith(color: colors.ink),
                    ),
                    const SizedBox(height: LockinSpacing.space1),
                    Text(
                      member.role,
                      style: typography.bodyS.copyWith(
                        color: colors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: LockinSpacing.space2),
              IconButton(
                tooltip: 'Remove member',
                onPressed: () {
                  lockinHaptic(
                    enabled: haptics,
                    kind: LockinHapticKind.selection,
                  );
                  ref
                      .read(accountabilityRepositoryProvider)
                      .removeMember(member.id);
                },
                icon: const Icon(
                  Icons.close,
                  size: LockinDimensions.iconNavigation,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({required this.displayName});

  final String displayName;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
    final String initials;
    if (parts.isEmpty) {
      initials = '?';
    } else if (parts.length == 1) {
      initials = String.fromCharCode(parts.first.runes.first).toUpperCase();
    } else {
      final first = String.fromCharCode(parts.first.runes.first);
      final last = String.fromCharCode(parts.last.runes.first);
      initials = '$first$last'.toUpperCase();
    }
    return Container(
      width: LockinDimensions.avatarSmall,
      height: LockinDimensions.avatarSmall,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.surfaceMuted,
        border: Border.all(color: colors.border, width: LockinSpacing.hairline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(LockinSpacing.space1),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            initials,
            style: typography.labelM.copyWith(color: colors.inkSecondary),
          ),
        ),
      ),
    );
  }
}

/// Flat challenge row with status, 4px progress rule, and dates.
class AccountabilityChallengeRow extends StatelessWidget {
  /// Creates a challenge row.
  const AccountabilityChallengeRow({super.key, required this.progress});

  /// Challenge progress represented by this row.
  final AccountabilityChallengeProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final challenge = progress.challenge;
    final metricLabel = switch (challenge.metric) {
      ChallengeMetric.tasks => 'tasks',
      ChallengeMetric.habitDays => 'habit days',
      ChallengeMetric.focusMinutes => 'focus minutes',
    };
    final status = progress.completed ? 'Complete' : 'Active';
    final progressLabel =
        '${progress.current} / ${challenge.target} $metricLabel'
        '${progress.completed ? ' · Complete' : ''}';
    final dates =
        '${challenge.startDate.toLocal().year}-${challenge.startDate.toLocal().month}-${challenge.startDate.toLocal().day}'
        ' – '
        '${challenge.endDate.toLocal().year}-${challenge.endDate.toLocal().month}-${challenge.endDate.toLocal().day}';
    final semanticLabel = [
      challenge.title,
      if (challenge.description.isNotEmpty) challenge.description,
      status,
      progressLabel,
      dates,
    ].join(', ');

    return Semantics(
      container: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LockinDimensions.habitRowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  challenge.title,
                  style: typography.bodyL.copyWith(color: colors.ink),
                ),
                const SizedBox(height: LockinSpacing.space1),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (challenge.description.isNotEmpty)
                      Expanded(
                        child: Text(
                          challenge.description,
                          style: typography.bodyS.copyWith(
                            color: colors.inkSecondary,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    if (challenge.description.isNotEmpty)
                      const SizedBox(width: LockinSpacing.space2),
                    Text(
                      status,
                      style: typography.bodyS.copyWith(
                        color: progress.completed
                            ? colors.success
                            : colors.inkSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LockinSpacing.space2),
                LinearProgressIndicator(
                  value: progress.progress,
                  minHeight: LockinSpacing.space1,
                  color: progress.completed
                      ? colors.progressComplete
                      : colors.progressFill,
                  backgroundColor: colors.progressTrack,
                ),
                const SizedBox(height: LockinSpacing.space2),
                Text(
                  progressLabel,
                  style: typography.bodyS.copyWith(
                    color: colors.inkSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: LockinSpacing.space1),
                Text(
                  dates,
                  style: typography.bodyS.copyWith(
                    color: colors.inkSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
