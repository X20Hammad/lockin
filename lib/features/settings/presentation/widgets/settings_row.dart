// Shared Quiet Ledger settings group, row, and divider widgets.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';

/// Divider inset when a row has a leading icon (COMPONENTS.md section 7.3).
const double _dividerInsetWithIcon = LockinDimensions.touchTarget;

/// Narrow content width where wide trailing actions stack below the row text.
const double _stackTrailingWidth = 360;

/// Text scale where wide trailing actions stack below the row text.
const double _stackTrailingTextScale = 1.4;

/// Plain uppercase section label used to group settings rows.
class SettingsGroupLabel extends StatelessWidget {
  /// Creates a settings group label.
  const SettingsGroupLabel(this.label, {super.key});

  /// Group name displayed with overline styling.
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Semantics(
      header: true,
      child: Text(
        label.toUpperCase(),
        style: typography.overline.copyWith(color: colors.inkSecondary),
      ),
    );
  }
}

/// One-pixel hairline divider for settings rows and groups.
class SettingsDivider extends StatelessWidget {
  /// Creates a settings divider.
  const SettingsDivider({super.key, this.hasLeadingIcon = false});

  /// Whether the row above uses a leading icon, which indents the divider.
  final bool hasLeadingIcon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return Padding(
      padding: EdgeInsets.only(
        left: hasLeadingIcon ? _dividerInsetWithIcon : 0,
      ),
      child: SizedBox(
        height: LockinSpacing.hairline,
        child: ColoredBox(color: colors.border),
      ),
    );
  }
}

/// Flat settings group bounded by hairline top and bottom rules.
class SettingsGroup extends StatelessWidget {
  /// Creates a settings group around [children].
  const SettingsGroup({super.key, required this.children});

  /// Rows and dividers in the group.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [const SettingsDivider(), ...children, const SettingsDivider()],
    );
  }
}

/// Flat Quiet Ledger settings or link row.
class SettingsRow extends StatelessWidget {
  /// Creates a settings row.
  const SettingsRow({
    super.key,
    this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
    this.showChevron = false,
    this.onTap,
    this.stackTrailingOnNarrow = false,
  });

  /// Optional leading outline icon.
  final IconData? icon;

  /// Optional functional colour for the leading icon.
  final Color? iconColor;

  /// Row title.
  final String title;

  /// Optional supporting copy.
  final String? subtitle;

  /// Optional trailing control or action.
  final Widget? trailing;

  /// Shows a trailing 20px chevron inside a 48px target.
  final bool showChevron;

  /// Makes the entire row an interactive link.
  final VoidCallback? onTap;

  /// Stacks [trailing] below the text on narrow widths or large text.
  final bool stackTrailingOnNarrow;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final chevron = showChevron
        ? ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: LockinDimensions.touchTarget,
                minHeight: LockinDimensions.touchTarget,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Icon(
                  Icons.chevron_right,
                  size: LockinDimensions.iconControl,
                  color: colors.inkSecondary,
                ),
              ),
            ),
          )
        : null;
    final resolvedTrailing = trailing ?? chevron;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackTrailing =
            stackTrailingOnNarrow &&
            resolvedTrailing != null &&
            (constraints.maxWidth < _stackTrailingWidth ||
                textScale > _stackTrailingTextScale);
        final leadingIcon = icon == null
            ? null
            : ExcludeSemantics(
                child: Icon(
                  icon,
                  size: LockinDimensions.iconControl,
                  color: iconColor ?? colors.inkSecondary,
                ),
              );
        final textBlock = MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: typography.bodyL.copyWith(color: colors.ink)),
              if (subtitle != null) ...[
                const SizedBox(height: LockinSpacing.space1),
                Text(
                  subtitle!,
                  style: typography.bodyS.copyWith(color: colors.inkSecondary),
                ),
              ],
            ],
          ),
        );
        final Widget content;
        if (stackTrailing) {
          content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (leadingIcon != null) ...[
                    leadingIcon,
                    const SizedBox(width: LockinSpacing.space2),
                  ],
                  Expanded(child: textBlock),
                ],
              ),
              const SizedBox(height: LockinSpacing.space2),
              Padding(
                padding: EdgeInsets.only(
                  left: leadingIcon == null
                      ? 0
                      : LockinDimensions.iconControl + LockinSpacing.space2,
                ),
                child: resolvedTrailing,
              ),
            ],
          );
        } else {
          content = Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                leadingIcon,
                const SizedBox(width: LockinSpacing.space2),
              ],
              Expanded(child: textBlock),
              if (resolvedTrailing != null) ...[
                const SizedBox(width: LockinSpacing.space3),
                resolvedTrailing,
              ],
            ],
          );
        }
        final padded = ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LockinDimensions.settingRowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
            child: content,
          ),
        );
        if (onTap == null) return padded;
        return MergeSemantics(
          child: Semantics(
            button: true,
            child: InkWell(onTap: onTap, child: padded),
          ),
        );
      },
    );
  }
}

/// Flat settings row controlled by a trailing switch.
class SettingsToggleRow extends StatelessWidget {
  /// Creates a switch settings row.
  const SettingsToggleRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  /// Leading outline icon.
  final IconData icon;

  /// Row title.
  final String title;

  /// Optional supporting copy.
  final String? subtitle;

  /// Current switch state.
  final bool value;

  /// Toggle callback; null disables the row.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final enabled = onChanged != null;
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ExcludeSemantics(
          child: Icon(
            icon,
            size: LockinDimensions.iconControl,
            color: colors.inkSecondary,
          ),
        ),
        const SizedBox(width: LockinSpacing.space2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: typography.bodyL.copyWith(color: colors.ink)),
              if (subtitle != null) ...[
                const SizedBox(height: LockinSpacing.space1),
                Text(
                  subtitle!,
                  style: typography.bodyS.copyWith(color: colors.inkSecondary),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: LockinSpacing.space3),
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: LockinDimensions.touchTarget,
            minHeight: LockinDimensions.touchTarget,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: Switch(value: value, onChanged: enabled ? (_) {} : null),
              ),
            ),
          ),
        ),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: enabled,
        child: InkWell(
          onTap: enabled ? () => onChanged!(!value) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: LockinDimensions.settingRowMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: LockinSpacing.space3,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
