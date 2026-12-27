// Shared Quiet Ledger panel, heading, state, and control components.

import 'package:material_ui/material_ui.dart';

import '../theme/lockin_colors.dart';
import '../theme/lockin_dimensions.dart';
import '../theme/lockin_spacing.dart';
import '../theme/lockin_typography.dart';

/// Compact surface radius from FOUNDATIONS.md section 4.7 (`radius8`).
const double _surfaceRadius = 8;

/// Primary-focus surface border width from COMPONENTS.md section 6.
const double _emphasisBorderWidth = 1.5;

/// A flat Quiet Ledger surface with an optional ink emphasis border.
class LockinPanel extends StatelessWidget {
  /// Creates a panel around [child].
  const LockinPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(LockinSpacing.space5),
    this.accent = false,
  });

  /// Panel content.
  final Widget child;

  /// Inner spacing.
  final EdgeInsetsGeometry padding;

  /// Adds the documented 1.5px ink emphasis border for primary content.
  ///
  /// The parameter name is retained for compatibility with existing call
  /// sites; it no longer applies a coloured accent or shadow.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(_surfaceRadius),
        border: Border.all(
          color: accent ? colors.ink : colors.border,
          width: accent ? _emphasisBorderWidth : LockinSpacing.hairline,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Typographic heading with optional context label and action.
class LockinSectionHeading extends StatelessWidget {
  /// Creates a heading for a screen section.
  const LockinSectionHeading({
    super.key,
    required this.title,
    this.eyebrow,
    this.action,
    this.onAction,
  });

  /// Main section title.
  final String title;

  /// Optional context label rendered after the title.
  final String? eyebrow;

  /// Optional action label.
  final String? action;

  /// Action callback.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        0,
        LockinSpacing.space8,
        0,
        LockinSpacing.space3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: typography.titleL.copyWith(color: colors.ink),
                  ),
                ),
              ),
              if (action != null) ...[
                const SizedBox(width: LockinSpacing.space2),
                TextButton(onPressed: onAction, child: Text(action!)),
              ],
            ],
          ),
          if (eyebrow != null) ...[
            const SizedBox(height: LockinSpacing.space1),
            Text(
              eyebrow!,
              style: typography.bodyS.copyWith(color: colors.inkSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// Small uppercase context descriptor using the approved overline token.
class LockinEyebrow extends StatelessWidget {
  /// Creates a concise descriptor.
  const LockinEyebrow(this.label, {super.key});

  /// Text displayed as the descriptor.
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Text(
      label.toUpperCase(),
      style: typography.overline.copyWith(color: colors.inkSecondary),
    );
  }
}

/// Full-page Quiet Ledger empty or error state from COMPONENTS.md section 13.
class LockinEmptyState extends StatelessWidget {
  /// Creates a centered empty or error state.
  const LockinEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.danger = false,
  });

  /// Outlined state icon.
  final IconData icon;

  /// Main state heading.
  final String title;

  /// Optional supporting copy.
  final String? message;

  /// Optional action button label.
  final String? actionLabel;

  /// Optional action callback.
  final VoidCallback? onAction;

  /// Uses the danger token for error icons.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: LockinDimensions.emptyStateMaxWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: LockinDimensions.iconEmptyState,
                color: danger ? colors.danger : colors.inkSecondary,
              ),
              const SizedBox(height: LockinSpacing.space4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: typography.titleL.copyWith(color: colors.ink),
              ),
              if (message != null) ...[
                const SizedBox(height: LockinSpacing.space2),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: typography.bodyM.copyWith(color: colors.inkSecondary),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: LockinSpacing.space6),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Form subgroup label using the Quiet Ledger title style and header semantics.
class LockinFormSectionLabel extends StatelessWidget {
  /// Creates a form subgroup label.
  const LockinFormSectionLabel(this.text, {super.key});

  /// Label text.
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Semantics(
      header: true,
      child: Text(text, style: typography.titleL.copyWith(color: colors.ink)),
    );
  }
}

/// Builds a Quiet Ledger single-select chip with shared styling and semantics.
ChoiceChip lockinChoiceChip({
  required BuildContext context,
  Key? key,
  required String label,
  required bool selected,
  required VoidCallback onTap,
  bool enabled = true,
  Widget? avatar,
}) {
  final colors = Theme.of(context).extension<LockinColors>()!;
  final typography = Theme.of(context).extension<LockinTypography>()!;
  return ChoiceChip(
    key: key,
    avatar: avatar,
    label: Text(label),
    selected: selected,
    onSelected: enabled ? (_) => onTap() : null,
    showCheckmark: false,
    backgroundColor: colors.canvas,
    selectedColor: colors.ink,
    disabledColor: colors.disabledSurface,
    side: BorderSide(color: colors.borderInteractive),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_surfaceRadius),
    ),
    labelStyle: typography.labelM.copyWith(
      color: selected ? colors.onPrimary : colors.ink,
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}
