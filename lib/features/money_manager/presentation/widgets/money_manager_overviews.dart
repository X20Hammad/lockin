// Quiet Ledger budget, category, and monthly-budget overview rows.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../data/money_manager_repository.dart';
import '../../domain/money_models.dart';
import 'money_manager_widgets.dart';

/// Current-month budget progress row with a flat semantic status line.
class MoneyManagerBudgetOverview extends ConsumerWidget {
  /// Creates the current-month budget overview.
  const MoneyManagerBudgetOverview({
    super.key,
    required this.monthKey,
    required this.monthExpensesMinor,
    required this.currency,
  });

  /// Current month key.
  final String monthKey;

  /// Current-month expense total in minor units.
  final int monthExpensesMinor;

  /// Selected display currency.
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<int?>(
      future: ref
          .read(moneyManagerRepositoryProvider)
          .getBudget(monthKey, currencyCode: currency),
      builder: (context, snapshot) {
        final limit = snapshot.data;
        if (limit == null) {
          return const MoneyManagerInlineMessage(
            message: 'No monthly budget set.',
          );
        }
        final remaining = limit - monthExpensesMinor;
        final consumed = limit == 0
            ? 0.0
            : (monthExpensesMinor / limit).clamp(0, 1).toDouble();
        final exceeded = remaining < 0;
        final warning = !exceeded && consumed >= 0.8;
        final colors = Theme.of(context).extension<LockinColors>()!;
        final typography = Theme.of(context).extension<LockinTypography>()!;
        final statusColor = exceeded
            ? colors.danger
            : warning
            ? colors.warning
            : colors.success;
        final status = exceeded
            ? 'Budget exceeded'
            : warning
            ? 'Near budget limit'
            : 'Budget on track';
        final details =
            '${(monthExpensesMinor / 100).toStringAsFixed(2)} spent'
            ' · ${(remaining.abs() / 100).toStringAsFixed(2)} $currency'
            '${exceeded ? ' over budget' : ' remaining'}';
        return Semantics(
          label: '$status, $details',
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: LockinDimensions.habitRowMinHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: LockinSpacing.space3,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      status,
                      style: typography.bodyL.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: LockinSpacing.space2),
                    MoneyManagerProgressBar(
                      value: consumed,
                      color: statusColor,
                    ),
                    const SizedBox(height: LockinSpacing.space2),
                    Text(
                      details,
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
      },
    );
  }
}

/// Flat category-spending progress rows for the current month.
class MoneyManagerCategoryOverview extends StatelessWidget {
  /// Creates the category overview.
  const MoneyManagerCategoryOverview({
    super.key,
    required this.items,
    required this.currency,
  });

  /// Current-month transactions in the selected currency.
  final List<MoneyTransaction> items;

  /// Selected display currency.
  final String currency;

  @override
  Widget build(BuildContext context) {
    final totals = <String, int>{};
    for (final item in items.where(
      (item) => item.type == MoneyTransactionType.expense,
    )) {
      totals[item.category] = (totals[item.category] ?? 0) + item.amountMinor;
    }
    if (totals.isEmpty) {
      return const MoneyManagerInlineMessage(
        message: 'No expense data this month.',
      );
    }
    final max = totals.values.fold<int>(
      0,
      (maximum, value) => value > maximum ? value : maximum,
    );
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totals.entries.length,
      itemBuilder: (context, index) {
        final entry = totals.entries.elementAt(index);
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
                        entry.key,
                        style: typography.bodyL.copyWith(color: colors.ink),
                      ),
                    ),
                    const SizedBox(width: LockinSpacing.space2),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${(entry.value / 100).toStringAsFixed(2)} $currency',
                          style: typography.bodyM.copyWith(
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
                MoneyManagerProgressBar(value: entry.value / max),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Flat row for one saved monthly budget.
class MoneyManagerMonthlyBudgetRow extends StatelessWidget {
  /// Creates a saved monthly budget row.
  const MoneyManagerMonthlyBudgetRow({
    super.key,
    required this.budget,
    required this.currency,
  });

  /// Saved budget record.
  final MoneyBudget budget;

  /// Selected display currency.
  final String currency;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: LockinDimensions.settingRowMinHeight,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                budget.monthKey,
                style: typography.bodyL.copyWith(color: colors.ink),
              ),
            ),
            const SizedBox(width: LockinSpacing.space2),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  '${(budget.limitMinor / 100).toStringAsFixed(2)} $currency',
                  style: typography.bodyM.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
