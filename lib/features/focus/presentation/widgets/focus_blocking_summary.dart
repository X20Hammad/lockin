// Focus screen summary of app-blocking readiness and session state.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/application/interaction_preferences.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_dimensions.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';
import '../../../../core/widgets/lockin_motion.dart';
import '../../application/focus_blocking_providers.dart';
import '../../domain/focus_session.dart';

/// Shows blocker status and opens the app-selection and permission screen.
class FocusBlockingSummary extends ConsumerWidget {
  /// Creates the Focus blocker summary.
  const FocusBlockingSummary({super.key, required this.session});

  /// Current persisted or active session, if any.
  final FocusSession? session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(focusBlockingStatusProvider);
    final isPaused = session?.status == FocusSessionStatus.paused;
    final isRunning = session?.status == FocusSessionStatus.running;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, thickness: 1, color: colors.border),
        InkWell(
          onTap: () {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
            context.push(RoutePaths.focusApps);
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: LockinDimensions.touchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: LockinSpacing.space3,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: isRunning ? colors.info : colors.inkSecondary,
                    size: LockinDimensions.iconControl,
                  ),
                  const SizedBox(width: LockinSpacing.space3),
                  Expanded(
                    child: status.when(
                      loading: () => Text(
                        'Checking blocker status',
                        style: typography.bodyS.copyWith(
                          color: colors.inkSecondary,
                        ),
                      ),
                      error: (_, _) => const _BlockerStatusText(
                        title: 'Blocker status unavailable',
                        detail:
                            'Open Focus settings to refresh the connection.',
                      ),
                      data: (value) {
                        if (!value.supported) {
                          return const _BlockerStatusText(
                            title: 'Android only',
                            detail: 'iOS does not provide this app-blocking feature.',
                          );
                        }
                        if (!value.disclosureAccepted) {
                          return const _BlockerStatusText(
                            title: 'Consent required',
                            detail: 'Review the Accessibility disclosure to continue.',
                          );
                        }
                        if (!value.accessibilityEnabled) {
                          return const _BlockerStatusText(
                            title: 'Service not enabled',
                            detail: 'Enable Lockin in Android Accessibility settings.',
                          );
                        }
                        if (value.selectedPackages.isEmpty) {
                          return const _BlockerStatusText(
                            title: 'No apps selected',
                            detail:
                                'Choose apps to block during Focus sessions.',
                          );
                        }
                        if (isPaused) {
                          return _BlockerStatusText(
                            title: 'Blocking paused',
                            detail:
                                '${value.selectedPackages.length} selected apps are accessible until you resume.',
                          );
                        }
                        if (isRunning && value.focusBlockingActive) {
                          return _BlockerStatusText(
                            title: 'Blocking active',
                            detail:
                                '${value.selectedPackages.length} selected apps are blocked until Focus ends.',
                          );
                        }
                        return _BlockerStatusText(
                          title: 'Ready for Focus',
                          detail:
                              '${value.selectedPackages.length} apps selected. Blocking starts with a running session.',
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: LockinSpacing.space2),
                  Icon(
                    Icons.chevron_right,
                    size: LockinDimensions.iconControl,
                    color: colors.inkSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        Divider(height: 1, thickness: 1, color: colors.border),
      ],
    );
  }
}

class _BlockerStatusText extends StatelessWidget {
  const _BlockerStatusText({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: LockinSpacing.space1),
      Text(detail, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}
