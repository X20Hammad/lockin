// Local-first accountability dashboard for groups and challenges.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_layout.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../../gamification/data/gamification_service.dart';
import '../../gamification/domain/gamification_snapshot.dart';
import '../application/accountability_providers.dart';
import '../data/drift_accountability_repository.dart';
import 'widgets/accountability_rows.dart';

/// Local-first accountability dashboard for groups and challenges.
class AccountabilityScreen extends ConsumerWidget {
  const AccountabilityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(accountabilityGroupsProvider);
    final challenges = ref.watch(accountabilityChallengesProvider);
    final gamification = ref.watch(gamificationSnapshotProvider);
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;

    final slivers = <Widget>[
      const SliverToBoxAdapter(
        child: LockinPageHeader(
          title: 'Accountability',
          supportingText: 'Groups and members are managed locally on this device. No participant data is synchronized or shared with real users until a cloud backend is connected.',
        ),
      ),
      SliverToBoxAdapter(
        child: gamification.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (snapshot) => _PersonalContribution(snapshot: snapshot),
        ),
      ),
      const SliverToBoxAdapter(child: LockinSectionHeading(title: 'Groups')),
      ...groups.when(
        loading: () => const [
          SliverToBoxAdapter(child: AccountabilitySectionSkeleton()),
        ],
        error: (_, _) => const [
          SliverToBoxAdapter(
            child: LockinEmptyState(
              icon: Icons.error_outline,
              title: 'Could not load local groups.',
              danger: true,
            ),
          ),
        ],
        data: (items) => items.isEmpty
            ? [
                SliverToBoxAdapter(
                  child: LockinEmptyState(
                    icon: Icons.groups_outlined,
                    title: 'Create a local accountability group to organize shared goals.',
                    actionLabel: 'New group',
                    onAction: () {
                      lockinHaptic(
                        enabled: haptics,
                        kind: LockinHapticKind.light,
                      );
                      _showCreateGroup(context, ref, haptics);
                    },
                  ),
                ),
              ]
            : [
                const SliverToBoxAdapter(child: AccountabilityHairline()),
                SliverList.separated(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final group = items[index];
                    return AccountabilityGroupRow(
                      key: ValueKey<String>('accountability-group-${group.id}'),
                      group: group,
                    );
                  },
                  separatorBuilder: (_, _) => const AccountabilityHairline(),
                ),
                const SliverToBoxAdapter(child: AccountabilityHairline()),
              ],
      ),
      const SliverToBoxAdapter(
        child: LockinSectionHeading(title: 'Challenges'),
      ),
      ...challenges.when(
        loading: () => const [
          SliverToBoxAdapter(child: AccountabilitySectionSkeleton()),
        ],
        error: (_, _) => const [
          SliverToBoxAdapter(
            child: LockinEmptyState(
              icon: Icons.error_outline,
              title: 'Could not calculate challenges.',
              danger: true,
            ),
          ),
        ],
        data: (items) => items.isEmpty
            ? const [
                SliverToBoxAdapter(
                  child: LockinEmptyState(
                    icon: Icons.flag_outlined,
                    title: 'No challenges have been created yet.',
                  ),
                ),
              ]
            : [
                const SliverToBoxAdapter(child: AccountabilityHairline()),
                SliverList.separated(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final progress = items[index];
                    return AccountabilityChallengeRow(
                      key: ValueKey<String>(
                        'accountability-challenge-${progress.challenge.id}',
                      ),
                      progress: progress,
                    );
                  },
                  separatorBuilder: (_, _) => const AccountabilityHairline(),
                ),
                const SliverToBoxAdapter(child: AccountabilityHairline()),
              ],
      ),
      const SliverPadding(
        padding: EdgeInsets.only(bottom: LockinSpacing.space8),
      ),
    ];

    return LockinPage(
      contentWidth: LockinPageContentWidth.reading,
      bottomClearance: LockinPageBottomClearance.fullScreen,
      scrollable: false,
      appBarActions: [
        IconButton(
          key: const ValueKey<String>('accountability-add-group'),
          tooltip: 'New group',
          onPressed: () {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
            _showCreateGroup(context, ref, haptics);
          },
          icon: const Icon(Icons.add, size: LockinDimensions.iconNavigation),
        ),
      ],
      // The expanded scroll view fills the remaining height of LockinPage's
      // scrollable:false content column.
      body: Expanded(
        child: CustomScrollView(
          key: const ValueKey<String>('accountability_scroll'),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: slivers,
        ),
      ),
    );
  }

  Future<void> _showCreateGroup(
    BuildContext context,
    WidgetRef ref,
    bool haptics,
  ) async {
    final name = TextEditingController();
    final description = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        constraints: const BoxConstraints(maxWidth: LockinLayout.formMaxWidth),
        title: const Text('Create local group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Group name'),
              maxLength: 60,
            ),
            const SizedBox(height: LockinSpacing.space3),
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
            onPressed: () {
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
              Navigator.pop(dialogContext, true);
            },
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

class _PersonalContribution extends StatelessWidget {
  const _PersonalContribution({required this.snapshot});

  final GamificationSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.bolt,
            size: LockinDimensions.iconControl,
            color: colors.inkSecondary,
          ),
        ),
        const SizedBox(width: LockinSpacing.space2),
        Expanded(
          child: Text(
            'Personal contribution: Level ${snapshot.level.level} · ${snapshot.level.totalXp} XP',
            style: typography.bodyM.copyWith(color: colors.inkSecondary),
          ),
        ),
      ],
    );
  }
}
