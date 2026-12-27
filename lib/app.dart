// Root application widget configuring routing and dynamic theme state.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/lockin_scroll_behavior.dart';
import 'core/utils/notification_log.dart';
import 'features/settings/application/theme_mode_controller.dart';
import 'features/reminders/application/reminder_providers.dart';
import 'features/focus/application/focus_providers.dart';
import 'core/application/interaction_preferences.dart';
import 'core/firebase/cloud_sync_service.dart';

/// Root widget of the Lockin application.
class LockinApp extends ConsumerStatefulWidget {
  const LockinApp({super.key});

  @override
  ConsumerState<LockinApp> createState() => _LockinAppState();
}

class _LockinAppState extends ConsumerState<LockinApp>
    with WidgetsBindingObserver {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  bool _restoring = false;
  bool _permissionNoticeShown = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restore());
  }

  Future<void> _restore() async {
    if (_restoring) return;
    _restoring = true;
    try {
      try {
        await ref.read(reminderRepositoryProvider).restoreAll();
      } catch (error) {
        NotificationLog.error('Reminder restoration failed: $error');
      }
      try {
        await ref.read(focusControllerProvider.notifier).restore();
      } catch (error) {
        NotificationLog.error('Focus restoration failed: $error');
      }
      await _warnWhenNotificationsBlocked();
    } finally {
      _restoring = false;
    }
  }

  /// Surfaces a one-time route to system settings when reminders exist but
  /// the OS no longer allows this app to post notifications.
  Future<void> _warnWhenNotificationsBlocked() async {
    if (_permissionNoticeShown) return;
    final notifications = ref.read(localNotificationServiceProvider);
    if (await notifications.areNotificationsEnabled()) return;
    if (!await ref.read(reminderRepositoryProvider).hasEnabledReminders()) {
      return;
    }
    _permissionNoticeShown = true;
    NotificationLog.warn(
      'Reminders are enabled but notifications are blocked by the system.',
    );
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: const Text(
          'Notifications are turned off, so your reminders cannot appear.',
        ),
        action: SnackBarAction(
          label: 'Open settings',
          onPressed: notifications.openNotificationSettings,
        ),
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _restore();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final interactions = ref.watch(interactionPreferencesProvider);
    ref.watch(cloudSyncStatusProvider);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations:
            MediaQuery.disableAnimationsOf(context) ||
            interactions.reduceMotion,
      ),
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: _messengerKey,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        scrollBehavior: const LockinScrollBehavior(),
        routerConfig: router,
      ),
    );
  }
}
