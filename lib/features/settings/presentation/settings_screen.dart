// Settings presentation screen with appearance and app metadata controls.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/firebase/firebase_status.dart';
import '../../../core/firebase/cloud_sync_service.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/router/route_names.dart';
import '../../auth/application/auth_controller.dart';
import '../../../core/application/interaction_preferences.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../application/theme_mode_controller.dart';

/// Settings screen providing configuration for appearance and application details.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final currentThemeMode = ref.watch(themeModeControllerProvider);
    final auth = ref.watch(authControllerProvider);
    final interactions = ref.watch(interactionPreferencesProvider);
    final firebaseStatus = ref.watch(firebaseStatusProvider);
    final cloudSyncStatus = ref.watch(cloudSyncStatusProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Personalize'), Text('Settings')],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacing16,
            vertical: AppConstants.spacing20,
          ),
          children: [
            Card(
              child: ListTile(
                leading: Icon(
                  cloudSyncStatus.kind == CloudSyncStatusKind.synced
                      ? Icons.cloud_done_outlined
                      : cloudSyncStatus.kind == CloudSyncStatusKind.offline
                      ? Icons.cloud_off_outlined
                      : Icons.sync,
                ),
                title: const Text('Local / cloud sync'),
                subtitle: Text(cloudSyncStatus.message),
              ),
            ),
            const SizedBox(height: AppConstants.spacing12),
            Card(
              child: ListTile(
                leading: Icon(
                  firebaseStatus.isConnected
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_off_outlined,
                  color: firebaseStatus.isConnected
                      ? colorScheme.secondary
                      : colorScheme.error,
                ),
                title: const Text('Firebase foundation'),
                subtitle: Text(firebaseStatus.message),
              ),
            ),
            const SizedBox(height: AppConstants.spacing12),
            const LockinSectionHeading(
              title: 'Account',
              eyebrow: 'Lockin cloud',
            ),
            Card(
              child: auth.isAuthenticated
                  ? ListTile(
                      leading: Icon(
                        Icons.account_circle_outlined,
                        color: colorScheme.secondary,
                      ),
                      title: Text(auth.user?.displayName ?? auth.user!.email),
                      subtitle: const Text('Authenticated account'),
                      trailing: TextButton(
                        onPressed: () async {
                          await ref
                              .read(authControllerProvider.notifier)
                              .signOut();
                        },
                        child: const Text('Log out'),
                      ),
                    )
                  : ListTile(
                      leading: Icon(
                        Icons.offline_bolt_outlined,
                        color: colorScheme.secondary,
                      ),
                      title: const Text('Local mode'),
                      subtitle: const Text(
                        'Your tasks and habits stay on this device. No account is required.',
                      ),
                      trailing: Wrap(
                        spacing: AppConstants.spacing4,
                        children: [
                          TextButton(
                            onPressed: () => context.push(RoutePaths.login),
                            child: const Text('Log in'),
                          ),
                          FilledButton(
                            onPressed: () => context.push(RoutePaths.signUp),
                            child: const Text('Sign up'),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: AppConstants.spacing12),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.person_outline,
                  color: colorScheme.secondary,
                ),
                title: const Text('Profile & personalization'),
                subtitle: const Text(
                  'Display name, bio, image, goals, and focus preferences',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(RoutePaths.profile),
              ),
            ),
            const SizedBox(height: AppConstants.spacing12),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.apps_outlined,
                  color: colorScheme.secondary,
                ),
                title: const Text('More Tools'),
                subtitle: const Text('Study Hub and Money Manager'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(RoutePaths.moreTools),
              ),
            ),
            const SizedBox(height: AppConstants.spacing12),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.groups_outlined,
                  color: colorScheme.secondary,
                ),
                title: const Text('Accountability groups'),
                subtitle: const Text(
                  'Local group members and productivity challenges',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(RoutePaths.accountability),
              ),
            ),
            const SizedBox(height: AppConstants.spacing32),
            const LockinSectionHeading(
              title: 'Appearance',
              eyebrow: 'Interface',
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Theme', style: textTheme.titleMedium),
                    const SizedBox(height: AppConstants.spacing4),
                    Text(
                      'Choose how Lockin looks to maintain focus in any environment.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppConstants.spacing16),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_outlined),
                            label: Text('System'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined),
                            label: Text('Light'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {currentThemeMode},
                        onSelectionChanged: (Set<ThemeMode> selection) async {
                          try {
                            final saved = await ref
                                .read(themeModeControllerProvider.notifier)
                                .setThemeMode(selection.first);
                            if (!saved && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Could not save the theme preference.',
                                  ),
                                ),
                              );
                            }
                          } on Exception {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Could not save the theme preference.',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacing32),
            const LockinSectionHeading(
              title: 'Motion & feedback',
              eyebrow: 'Interaction',
            ),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.vibration),
                    title: const Text('Meaningful haptics'),
                    subtitle: const Text(
                      'Feedback for task and habit completions.',
                    ),
                    value: interactions.hapticsEnabled,
                    onChanged: (enabled) {
                      lockinHaptic(enabled: enabled, success: true);
                      ref
                          .read(interactionPreferencesProvider.notifier)
                          .setHaptics(enabled);
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.motion_photos_off_outlined),
                    title: const Text('Reduce motion'),
                    subtitle: const Text(
                      'Minimize transitions and celebratory movement.',
                    ),
                    value:
                        interactions.reduceMotion ||
                        MediaQuery.disableAnimationsOf(context),
                    onChanged: MediaQuery.disableAnimationsOf(context)
                        ? null
                        : (enabled) => ref
                              .read(interactionPreferencesProvider.notifier)
                              .setReduceMotion(enabled),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacing32),
            const LockinSectionHeading(title: 'About', eyebrow: 'Lockin'),
            Card(
              child: ListTile(
                leading: Container(
                  width: 40.0,
                  height: 40.0,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.info_outline,
                    color: colorScheme.primary,
                    size: AppConstants.iconMedium,
                  ),
                ),
                title: const Text(AppConstants.appName),
                subtitle: const Text('Version ${AppConstants.appVersion}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
