// Shared Quiet Ledger primitives used by the Money Manager presentation.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../../../core/widgets/lockin_motion.dart';

/// Hairline divider between flat Money Manager rows inside the page margin.
class MoneyManagerRowDivider extends StatelessWidget {
  /// Creates a row divider.
  const MoneyManagerRowDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return Divider(
      height: LockinSpacing.hairline,
      thickness: LockinSpacing.hairline,
      color: colors.border,
    );
  }
}

/// Inline empty or supporting message for a ledger subsection.
class MoneyManagerInlineMessage extends StatelessWidget {
  /// Creates an inline message.
  const MoneyManagerInlineMessage({super.key, required this.message});

  /// Message text.
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
      child: Text(
        message,
        style: typography.bodyM.copyWith(color: colors.inkSecondary),
      ),
    );
  }
}

/// Flat subsection heading such as the listed monthly budgets label.
class MoneyManagerSubheading extends StatelessWidget {
  /// Creates a subsection heading.
  const MoneyManagerSubheading({super.key, required this.title});

  /// Heading text.
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Semantics(
      header: true,
      child: Text(title, style: typography.titleM.copyWith(color: colors.ink)),
    );
  }
}

/// Quiet Ledger 4px progress rule used by budget, category, and savings rows.
class MoneyManagerProgressBar extends StatelessWidget {
  /// Creates a progress rule with the documented 4px height.
  const MoneyManagerProgressBar({super.key, required this.value, this.color});

  /// Progress in the range 0 to 1.
  final double value;

  /// Optional functional fill colour; defaults to the neutral progress fill.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return LinearProgressIndicator(
      value: value,
      minHeight: LockinSpacing.space1,
      color: color ?? colors.progressFill,
      backgroundColor: colors.progressTrack,
    );
  }
}

/// Local skeleton summary and 64px rows shown while transactions load.
class MoneyManagerLoadingSkeleton extends StatelessWidget {
  /// Creates the Money Manager loading skeleton.
  const MoneyManagerLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.25,
            child: LockinSkeleton(height: LockinSpacing.space4),
          ),
          const SizedBox(height: LockinSpacing.space1),
          const FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.7,
            child: LockinSkeleton(height: LockinSpacing.space10),
          ),
          const SizedBox(height: LockinSpacing.space4),
          const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.4,
                      child: LockinSkeleton(height: LockinSpacing.space3),
                    ),
                    SizedBox(height: LockinSpacing.space1),
                    FractionallySizedBox(
                      widthFactor: 0.75,
                      child: LockinSkeleton(height: LockinSpacing.space6),
                    ),
                  ],
                ),
              ),
              SizedBox(width: LockinSpacing.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.45,
                      child: LockinSkeleton(height: LockinSpacing.space3),
                    ),
                    SizedBox(height: LockinSpacing.space1),
                    FractionallySizedBox(
                      widthFactor: 0.8,
                      child: LockinSkeleton(height: LockinSpacing.space6),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: LockinSpacing.space6),
          for (var index = 0; index < 4; index++) ...[
            if (index > 0) const MoneyManagerRowDivider(),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: LockinDimensions.taskRowMinHeight,
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: LockinSpacing.space2),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FractionallySizedBox(
                            widthFactor: 0.6,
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
                    SizedBox(width: LockinSpacing.space3),
                    LockinSkeleton(
                      width: LockinSpacing.space16,
                      height: LockinSpacing.space4,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
