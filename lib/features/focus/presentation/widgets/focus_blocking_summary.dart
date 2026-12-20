// Focus screen summary of app-blocking readiness and session state.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/lockin_components.dart';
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
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LockinSectionHeading(
          title: 'App blocking',
          eyebrow: 'Focus safeguards',
        ),
        LockinPanel(
          accent: isRunning,
          child: Row(
            children: [
              Icon(
                Icons.shield_outlined,
                color: scheme.secondary,
                size: AppConstants.iconLarge,
              ),
              const SizedBox(width: AppConstants.spacing12),
              Expanded(
                child: status.when(
                  loading: () => const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Checking blocker status'),
                      SizedBox(height: AppConstants.spacing8),
                      LinearProgressIndicator(),
                    ],
                  ),
                  error: (_, _) => const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Blocker status unavailable'),
                      Text('Open Focus settings to refresh the connection.'),
                    ],
                  ),
                  data: (value) {
                    if (!value.supported) {
                      return const _BlockerStatusText(
                        title: 'Android only',
                        detail:
                            'iOS does not provide this app-blocking feature.',
                      );
                    }
                    if (!value.disclosureAccepted) {
                      return const _BlockerStatusText(
                        title: 'Consent required',
                        detail:
                            'Review the Accessibility disclosure to continue.',
                      );
                    }
                    if (!value.accessibilityEnabled) {
                      return const _BlockerStatusText(
                        title: 'Service not enabled',
                        detail:
                            'Enable Lockin in Android Accessibility settings.',
                      );
                    }
                    if (value.selectedPackages.isEmpty) {
                      return const _BlockerStatusText(
                        title: 'No apps selected',
                        detail: 'Choose apps to block during Focus sessions.',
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
              const SizedBox(width: AppConstants.spacing8),
              IconButton(
                tooltip: 'Configure app blocking',
                onPressed: () => context.push(RoutePaths.focusApps),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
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
      const SizedBox(height: AppConstants.spacing4),
      Text(detail, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}
