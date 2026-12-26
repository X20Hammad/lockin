// Flat Quiet Ledger transaction row with signed, right-aligned amount.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../domain/money_models.dart';

/// Ledger row for one income or expense transaction.
class MoneyManagerTransactionRow extends StatelessWidget {
  /// Creates a transaction row.
  const MoneyManagerTransactionRow({
    super.key,
    required this.transaction,
    required this.amountText,
    required this.onTap,
  });

  /// Transaction represented by this row.
  final MoneyTransaction transaction;

  /// Formatted amount including its explicit sign.
  final String amountText;

  /// Opens the transaction editor.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final isIncome = transaction.type == MoneyTransactionType.income;
    final date =
        '${transaction.date.year}-${transaction.date.month.toString().padLeft(2, '0')}-${transaction.date.day.toString().padLeft(2, '0')}';
    final hasDescription =
        transaction.description != null && transaction.description!.isNotEmpty;
    final title = hasDescription
        ? transaction.description!
        : transaction.category;
    final typeLabel = isIncome ? 'Income' : 'Expense';
    final meta = hasDescription
        ? '$date · ${transaction.category} · $typeLabel'
        : '$date · $typeLabel';
    final amountColor = isIncome ? colors.success : colors.danger;
    final semanticLabel =
        '$typeLabel, $title, '
        '${hasDescription ? '${transaction.category}, ' : ''}'
        '$date, $amountText';

    return Semantics(
      button: true,
      label: semanticLabel,
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: LockinDimensions.taskRowMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: LockinSpacing.space2,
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
                          title,
                          style: typography.bodyL.copyWith(color: colors.ink),
                        ),
                        const SizedBox(height: LockinSpacing.space1),
                        Text(
                          meta,
                          style: typography.bodyS.copyWith(
                            color: colors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: LockinSpacing.space3),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        amountText,
                        style: typography.bodyM.copyWith(
                          color: amountColor,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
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
    );
  }
}
