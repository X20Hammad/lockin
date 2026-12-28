// Settings presentation screen with appearance, motion, account, and app info.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/firebase/cloud_sync_service.dart';
import '../../../core/firebase/firebase_status.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../../auth/application/auth_controller.dart';
import '../../reminders/application/reminder_providers.dart';
import '../application/theme_mode_controller.dart';
import 'widgets/settings_row.dart';

/// Settings screen providing configuration for appearance and application details.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen>
    with WidgetsBindingObserver {
  bool? _notificationsEnabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshNotificationStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshNotificationStatus();
    }
  }

  Future<void> _refreshNotificationStatus() async {
    try {
      final enabled = await ref
          .read(localNotificationServiceProvider)
          .areNotificationsEnabled();
      if (mounted && _notificationsEnabled != enabled) {
        setState(() => _notificationsEnabled = enabled);
      }
    } catch (_) {
      // Leave status unknown if notification service is unavailable in tests.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final currentThemeMode = ref.watch(themeModeControllerProvider);
    final auth = ref.watch(authControllerProvider);
    final interactions = ref.watch(interactionPreferencesProvider);
    final firebaseStatus = ref.watch(firebaseStatusProvider);
    final cloudSyncStatus = ref.watch(cloudSyncStatusProvider);
    final haptics = interactions.hapticsEnabled;
    final ambientReduceMotion = MediaQuery.disableAnimationsOf(context);
    final platformReduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    final systemReduceMotion =
        platformReduceMotion ||
        (ambientReduceMotion && !interactions.reduceMotion);
    final reduceMotionValue = interactions.reduceMotion || systemReduceMotion;
    final user = auth.user;

    final syncIcon = switch (cloudSyncStatus.kind) {
      CloudSyncStatusKind.synced => Icons.cloud_done_outlined,
      CloudSyncStatusKind.offline => Icons.cloud_off_outlined,
      _ => Icons.sync,
    };
    final syncColor = switch (cloudSyncStatus.kind) {
      CloudSyncStatusKind.synced => colors.success,
      CloudSyncStatusKind.offline => colors.warning,
      CloudSyncStatusKind.error => colors.danger,
      CloudSyncStatusKind.syncing => colors.info,
      CloudSyncStatusKind.idle => colors.info,
      CloudSyncStatusKind.localGuest => colors.inkSecondary,
    };
    final firebaseIcon = firebaseStatus.isConnected
        ? Icons.cloud_done_outlined
        : Icons.cloud_off_outlined;
    final firebaseColor = switch (firebaseStatus.status) {
      FirebaseInitializationStatus.connected => colors.success,
      FirebaseInitializationStatus.configurationRequired => colors.warning,
      FirebaseInitializationStatus.failed => colors.danger,
    };

    Future<void> selectTheme(ThemeMode mode) async {
      if (mode == currentThemeMode) return;
      lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
      try {
        final saved = await ref
            .read(themeModeControllerProvider.notifier)
            .setThemeMode(mode);
        if (!saved && context.mounted) {
          _showThemeSaveError(context);
        }
      } on Exception {
        if (context.mounted) {
          _showThemeSaveError(context);
        }
      }
    }

    return LockinPage(
      contentWidth: LockinPageContentWidth.reading,
      bottomClearance: LockinPageBottomClearance.navigation,
      header: const LockinPageHeader(title: 'Settings'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SettingsGroupLabel('Account'),
          const SizedBox(height: LockinSpacing.space2),
          SettingsGroup(
            children: [
              SettingsRow(
                key: const ValueKey<String>('settings-row-sync'),
                icon: syncIcon,
                iconColor: syncColor,
                title: 'Local / cloud sync',
                subtitle: cloudSyncStatus.message,
              ),
              const SettingsDivider(hasLeadingIcon: true),
              if (kDebugMode) ...[
                SettingsRow(
                  key: const ValueKey<String>('settings-row-firebase'),
                  icon: firebaseIcon,
                  iconColor: firebaseColor,
                  title: 'Firebase foundation',
                  subtitle: firebaseStatus.message,
                ),
                const SettingsDivider(hasLeadingIcon: true),
              ],
              if (auth.isAuthenticated)
                SettingsRow(
                  key: const ValueKey<String>('settings-row-account'),
                  icon: Icons.account_circle_outlined,
                  title: user?.displayName ?? user!.email,
                  subtitle: 'Authenticated account',
                  stackTrailingOnNarrow: true,
                  trailing: TextButton(
                    key: const ValueKey<String>('settings-logout'),
                    onPressed: () async {
                      lockinHaptic(
                        enabled: haptics,
                        kind: LockinHapticKind.light,
                      );
                      await ref.read(authControllerProvider.notifier).signOut();
                    },
                    child: const Text('Log out'),
                  ),
                )
              else
                SettingsRow(
                  key: const ValueKey<String>('settings-row-account'),
                  icon: Icons.offline_bolt_outlined,
                  title: 'Local mode',
                  subtitle: 'Your tasks and habits stay on this device. No account is required.',
                  stackTrailingOnNarrow: true,
                  trailing: Wrap(
                    spacing: LockinSpacing.space2,
                    runSpacing: LockinSpacing.space2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton(
                        key: const ValueKey<String>('settings-login'),
                        onPressed: () {
                          lockinHaptic(
                            enabled: haptics,
                            kind: LockinHapticKind.light,
                          );
                          context.push(RoutePaths.login);
                        },
                        child: const Text('Log in'),
                      ),
                      FilledButton(
                        key: const ValueKey<String>('settings-signup'),
                        onPressed: () {
                          lockinHaptic(
                            enabled: haptics,
                            kind: LockinHapticKind.light,
                          );
                          context.push(RoutePaths.signUp);
                        },
                        child: const Text('Sign up'),
                      ),
                    ],
                  ),
                ),
              const SettingsDivider(hasLeadingIcon: true),
              SettingsRow(
                key: const ValueKey<String>('settings-row-profile'),
                icon: Icons.person_outline,
                title: 'Profile & personalization',
                subtitle:
                    'Display name, bio, image, goals, and focus preferences',
                showChevron: true,
                onTap: () {
                  lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
                  context.push(RoutePaths.profile);
                },
              ),
              const SettingsDivider(hasLeadingIcon: true),
              SettingsRow(
                key: const ValueKey<String>('settings-row-more-tools'),
                icon: Icons.apps_outlined,
                title: 'More Tools',
                subtitle: 'Study Hub and Money Manager',
                showChevron: true,
                onTap: () {
                  lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
                  context.push(RoutePaths.moreTools);
                },
              ),
              const SettingsDivider(hasLeadingIcon: true),
              SettingsRow(
                key: const ValueKey<String>('settings-row-accountability'),
                icon: Icons.groups_outlined,
                title: 'Accountability groups',
                subtitle: 'Local group members and productivity challenges',
                showChevron: true,
                onTap: () {
                  lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
                  context.push(RoutePaths.accountability);
                },
              ),
            ],
          ),
          const SizedBox(height: LockinSpacing.space8),
          const SettingsGroupLabel('Appearance'),
          const SizedBox(height: LockinSpacing.space2),
          SettingsGroup(
            children: [
              _ThemeSettings(
                key: const ValueKey<String>('settings-theme-row'),
                mode: currentThemeMode,
                onSelected: selectTheme,
              ),
            ],
          ),
          const SizedBox(height: LockinSpacing.space8),
          const SettingsGroupLabel('Motion & feedback'),
          const SizedBox(height: LockinSpacing.space2),
          SettingsGroup(
            children: [
              SettingsToggleRow(
                key: const ValueKey<String>('settings-row-haptics'),
                icon: Icons.vibration,
                title: 'Meaningful haptics',
                subtitle: 'Feedback for task and habit completions.',
                value: interactions.hapticsEnabled,
                onChanged: (enabled) {
                  lockinHaptic(enabled: enabled, success: true);
                  ref
                      .read(interactionPreferencesProvider.notifier)
                      .setHaptics(enabled);
                },
              ),
              const SettingsDivider(hasLeadingIcon: true),
              SettingsToggleRow(
                key: const ValueKey<String>('settings-row-reduce-motion'),
                icon: Icons.motion_photos_off_outlined,
                title: 'Reduce motion',
                subtitle: 'Minimize transitions and celebratory movement.',
                value: reduceMotionValue,
                onChanged: systemReduceMotion
                    ? null
                    : (enabled) {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.selection,
                        );
                        ref
                            .read(interactionPreferencesProvider.notifier)
                            .setReduceMotion(enabled);
                      },
              ),
              if (_notificationsEnabled != null) ...[
                const SettingsDivider(hasLeadingIcon: true),
                SettingsRow(
                  key: const ValueKey<String>('settings-row-notifications'),
                  icon: _notificationsEnabled!
                      ? Icons.notifications_outlined
                      : Icons.notifications_off_outlined,
                  title: _notificationsEnabled!
                      ? 'Notifications are on'
                      : 'Notifications are off',
                  subtitle: _notificationsEnabled!
                      ? 'Reminders can appear at scheduled times.'
                      : 'Turn on notifications so reminders can appear.',
                  trailing: _notificationsEnabled!
                      ? null
                      : TextButton(
                          onPressed: () {
                            lockinHaptic(
                              enabled: haptics,
                              kind: LockinHapticKind.selection,
                            );
                            ref
                                .read(localNotificationServiceProvider)
                                .openNotificationSettings();
                          },
                          child: const Text('Open settings'),
                        ),
                ),
              ],
            ],
          ),
          const SizedBox(height: LockinSpacing.space8),
          const SettingsGroupLabel('About'),
          const SizedBox(height: LockinSpacing.space2),
          const SettingsGroup(
            children: [
              SettingsRow(
                key: ValueKey<String>('settings-row-about'),
                icon: Icons.info_outline,
                title: AppConstants.appName,
                subtitle: 'Version ${AppConstants.appVersion}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void _showThemeSaveError(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Could not save the theme preference.')),
  );
}

class _ThemeSettings extends StatelessWidget {
  const _ThemeSettings({
    super.key,
    required this.mode,
    required this.onSelected,
  });

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onSelected;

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme',
                    style: typography.bodyL.copyWith(color: colors.ink),
                  ),
                  const SizedBox(height: LockinSpacing.space1),
                  Text(
                    'Choose how Lockin looks to maintain focus in any environment.',
                    style: typography.bodyS.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LockinSpacing.space4),
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                key: const ValueKey<String>('settings-theme-scroll'),
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: constraints.maxWidth,
                    minHeight: LockinDimensions.touchTarget,
                  ),
                  child: SegmentedButton<ThemeMode>(
                    key: const ValueKey<String>('settings-theme-control'),
                    showSelectedIcon: false,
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
                    selected: {mode},
                    onSelectionChanged: (selection) {
                      if (selection.isEmpty) return;
                      onSelected(selection.first);
                    },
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
