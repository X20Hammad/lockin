// Flat Quiet Ledger summary header and actions for the Money Manager ledger.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';

/// Flat balance, income/expense, and monthly expense summary header.
class MoneyManagerSummaryHeader extends StatelessWidget {
  /// Creates the Money Manager summary header.
  const MoneyManagerSummaryHeader({
    super.key,
    required this.balanceText,
    required this.incomeText,
    required this.expensesText,
    required this.monthText,
    required this.onBudget,
    required this.onSavingsGoal,
    this.notice,
  });

  /// Formatted balance value.
  final String balanceText;

  /// Formatted signed income total.
  final String incomeText;

  /// Formatted signed expense total.
  final String expensesText;

  /// Formatted signed expense total for the current month.
  final String monthText;

  /// Optional mixed-currency exclusion notice.
  final String? notice;

  /// Opens the monthly budget editor.
  final VoidCallback onBudget;

  /// Opens the savings goal creator.
  final VoidCallback onSavingsGoal;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final stackMetrics =
        MediaQuery.textScalerOf(context).scale(1) >= 2 ||
        MediaQuery.sizeOf(context).width <= 320;
    final budgetButton = OutlinedButton.icon(
      onPressed: onBudget,
      icon: const Icon(
        Icons.pie_chart_outline,
        size: LockinDimensions.iconControl,
      ),
      label: const Text('Monthly budget'),
    );
    final savingsButton = OutlinedButton.icon(
      onPressed: onSavingsGoal,
      icon: const Icon(
        Icons.savings_outlined,
        size: LockinDimensions.iconControl,
      ),
      label: const Text('Savings goal'),
    );
    final incomeMetric = _SummaryMetric(
      label: 'Income',
      value: incomeText,
      valueColor: colors.success,
    );
    final expensesMetric = _SummaryMetric(
      label: 'Expenses',
      value: expensesText,
      valueColor: colors.danger,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: LockinSpacing.space6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (notice != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.info_outline,
                    size: LockinDimensions.iconControl,
                    color: colors.inkSecondary,
                  ),
                ),
                const SizedBox(width: LockinSpacing.space2),
                Expanded(
                  child: Text(
                    notice!,
                    style: typography.bodyS.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: LockinSpacing.space4),
          ],
          Text(
            'Balance',
            style: typography.bodyS.copyWith(color: colors.inkSecondary),
          ),
          const SizedBox(height: LockinSpacing.space1),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              balanceText,
              style: typography.numericL.copyWith(color: colors.ink),
            ),
          ),
          const SizedBox(height: LockinSpacing.space4),
          if (stackMetrics) ...[
            incomeMetric,
            const SizedBox(height: LockinSpacing.space3),
            expensesMetric,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: incomeMetric),
                const SizedBox(width: LockinSpacing.space4),
                Expanded(child: expensesMetric),
              ],
            ),
          const SizedBox(height: LockinSpacing.space3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  'This month',
                  style: typography.bodyS.copyWith(color: colors.inkSecondary),
                ),
              ),
              const SizedBox(width: LockinSpacing.space2),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    monthText,
                    style: typography.bodyM.copyWith(
                      color: colors.danger,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: LockinSpacing.space4),
          if (stackMetrics) ...[
            budgetButton,
            const SizedBox(height: LockinSpacing.space2),
            savingsButton,
          ] else
            Row(
              children: [
                Expanded(child: budgetButton),
                const SizedBox(width: LockinSpacing.space2),
                Expanded(child: savingsButton),
              ],
            ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: typography.bodyS.copyWith(color: colors.inkSecondary),
        ),
        const SizedBox(height: LockinSpacing.space1),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: typography.numericM.copyWith(color: valueColor),
          ),
        ),
      ],
    );
  }
}
