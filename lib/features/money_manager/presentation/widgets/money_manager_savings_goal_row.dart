// Flat Quiet Ledger savings goal row with contributions and goal editors.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/application/interaction_preferences.dart';
import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_layout.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../../../core/widgets/lockin_motion.dart';
import '../../data/money_manager_repository.dart';
import '../../domain/money_models.dart';
import 'money_manager_widgets.dart';

/// Savings goal progress row with contribution history and row actions.
class MoneyManagerSavingsGoalRow extends ConsumerWidget {
  /// Creates a savings goal row.
  const MoneyManagerSavingsGoalRow({
    super.key,
    required this.goal,
    required this.currency,
  });

  /// Savings goal represented by this row.
  final SavingsGoal goal;

  /// Selected display currency.
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;

    return FutureBuilder<int>(
      future: ref
          .read(moneyManagerRepositoryProvider)
          .contributedAmount(goal.id),
      builder: (context, snapshot) {
        final contributed = snapshot.data ?? 0;
        final progress = (contributed / goal.targetMinor)
            .clamp(0, 1)
            .toDouble();
        return ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LockinDimensions.habitRowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        goal.title,
                        style: typography.bodyL.copyWith(color: colors.ink),
                      ),
                    ),
                    const SizedBox(width: LockinSpacing.space2),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${(contributed / 100).toStringAsFixed(2)} / ${(goal.targetMinor / 100).toStringAsFixed(2)} $currency',
                          style: typography.bodyS.copyWith(
                            color: colors.ink,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LockinSpacing.space2),
                MoneyManagerProgressBar(value: progress),
                StreamBuilder<List<SavingsContribution>>(
                  stream: ref
                      .read(moneyManagerRepositoryProvider)
                      .watchContributions(goal.id),
                  builder: (context, snapshot) {
                    final contributions =
                        snapshot.data ?? const <SavingsContribution>[];
                    if (contributions.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    final recent = contributions
                        .take(5)
                        .toList(growable: false);
                    return Padding(
                      padding: const EdgeInsets.only(top: LockinSpacing.space2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Contribution history',
                            style: typography.labelM.copyWith(
                              color: colors.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: LockinSpacing.space1),
                          ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: recent.length,
                            itemBuilder: (context, index) {
                              final contribution = recent[index];
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: LockinSpacing.space1,
                                ),
                                child: Text(
                                  '${contribution.date.year}-${contribution.date.month.toString().padLeft(2, '0')}-${contribution.date.day.toString().padLeft(2, '0')} · ${(contribution.amountMinor / 100).toStringAsFixed(2)} $currency'
                                  '${contribution.note == null ? '' : ' · ${contribution.note}'}',
                                  style: typography.bodyS.copyWith(
                                    color: colors.inkSecondary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: LockinSpacing.space1),
                Wrap(
                  spacing: LockinSpacing.space1,
                  runSpacing: LockinSpacing.space1,
                  children: [
                    TextButton(
                      onPressed: () {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.light,
                        );
                        _showContribution(context, ref, goal);
                      },
                      child: const Text('Add contribution'),
                    ),
                    TextButton(
                      onPressed: () {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.light,
                        );
                        _showEditGoal(context, ref, goal);
                      },
                      child: const Text('Edit'),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: colors.danger,
                      ),
                      onPressed: () {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.selection,
                        );
                        ref
                            .read(moneyManagerRepositoryProvider)
                            .deleteSavingsGoal(goal.id);
                      },
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showEditGoal(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) async {
    final haptics = ref.read(interactionPreferencesProvider).hapticsEnabled;
    final title = TextEditingController(text: goal.title);
    final target = TextEditingController(
      text: (goal.targetMinor / 100).toStringAsFixed(2),
    );
    final description = TextEditingController(text: goal.description ?? '');
    var targetDate = goal.targetDate;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          constraints: const BoxConstraints(
            maxWidth: LockinLayout.formMaxWidth,
          ),
          title: const Text('Edit savings goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Goal name'),
              ),
              const SizedBox(height: LockinSpacing.space3),
              TextField(
                controller: target,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Target amount'),
              ),
              const SizedBox(height: LockinSpacing.space3),
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: LockinSpacing.space2),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: targetDate ?? DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) {
                    setDialogState(() => targetDate = picked);
                  }
                },
                child: Text(
                  targetDate == null
                      ? 'Set target date'
                      : 'Target: ${targetDate!.year}-${targetDate!.month}-${targetDate!.day}',
                ),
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
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (result != true) return;
    final minor = MoneyCalculations.parseMinorAmount(target.text);
    if (minor == null || minor <= 0) return;
    await ref
        .read(moneyManagerRepositoryProvider)
        .updateSavingsGoal(
          goal,
          title: title.text,
          targetMinor: minor,
          targetDate: targetDate,
          description: description.text,
        );
  }

  Future<void> _showContribution(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) async {
    final haptics = ref.read(interactionPreferencesProvider).hapticsEnabled;
    final amount = TextEditingController();
    final note = TextEditingController();
    var date = DateTime.now();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          constraints: const BoxConstraints(
            maxWidth: LockinLayout.formMaxWidth,
          ),
          title: const Text('Add contribution'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              const SizedBox(height: LockinSpacing.space3),
              TextField(
                controller: note,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              const SizedBox(height: LockinSpacing.space2),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setDialogState(() => date = picked);
                  }
                },
                child: const Text('Choose date'),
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
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (result != true) return;
    final minor = MoneyCalculations.parseMinorAmount(amount.text);
    if (minor == null || minor <= 0) return;
    await ref
        .read(moneyManagerRepositoryProvider)
        .addContribution(
          goalId: goal.id,
          amountMinor: minor,
          date: date,
          note: note.text,
        );
  }
}
