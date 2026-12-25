// Entry point for optional Lockin Study Hub and Money Manager tools.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';

/// Divider inset matching the 48px leading icon target in a settings row.
const double _dividerInsetWithIcon = LockinDimensions.touchTarget;

/// Hub screen linking to the optional Study Hub and Money Manager tools.
class MoreToolsScreen extends ConsumerWidget {
  const MoreToolsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;

    void openTool(String route) {
      lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
      context.push(route);
    }

    return LockinPage(
      contentWidth: LockinPageContentWidth.reading,
      bottomClearance: LockinPageBottomClearance.fullScreen,
      header: const LockinPageHeader(
        title: 'More Tools',
        supportingText:
            'Choose an optional tool. Lockin continues to work normally if '
            'you do not use them.',
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _MoreToolsHairline(),
          _MoreToolsRow(
            icon: Icons.menu_book_outlined,
            title: 'Study Hub',
            subtitle:
                'Search Open Library and maintain an offline reading library.',
            onTap: () => openTool(RoutePaths.studyHub),
          ),
          const _MoreToolsHairline(inset: _dividerInsetWithIcon),
          _MoreToolsRow(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Money Manager',
            subtitle:
                'Track income, expenses, budgets, and manually managed '
                'savings.',
            onTap: () => openTool(RoutePaths.moneyManager),
          ),
          const _MoreToolsHairline(),
        ],
      ),
    );
  }
}

class _MoreToolsRow extends StatelessWidget {
  const _MoreToolsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: LockinDimensions.settingRowMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: LockinSpacing.space3,
              ),
              child: Row(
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
                        Text(
                          title,
                          style: typography.bodyL.copyWith(color: colors.ink),
                        ),
                        const SizedBox(height: LockinSpacing.space1),
                        Text(
                          subtitle,
                          style: typography.bodyS.copyWith(
                            color: colors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: LockinSpacing.space3),
                  ExcludeSemantics(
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

class _MoreToolsHairline extends StatelessWidget {
  const _MoreToolsHairline({this.inset = 0});

  final double inset;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return Padding(
      padding: EdgeInsets.only(left: inset),
      child: SizedBox(
        height: LockinSpacing.hairline,
        child: ColoredBox(color: colors.border),
      ),
    );
  }
}
