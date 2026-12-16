// Root application widget configuring routing and dynamic theme state.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/application/theme_mode_controller.dart';
import 'features/reminders/application/reminder_providers.dart';
import 'features/focus/application/focus_providers.dart';

/// Root widget of the Lockin application.
class LockinApp extends ConsumerStatefulWidget {
  const LockinApp({super.key});

  @override
  ConsumerState<LockinApp> createState() => _LockinAppState();
}

class _LockinAppState extends ConsumerState<LockinApp>
    with WidgetsBindingObserver {
  bool _restoring = false;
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
      } catch (_) {
        /* Local scheduling failures must not block app startup. */
      }
      try {
        await ref.read(focusControllerProvider.notifier).restore();
      } catch (_) {
        /* Focus recovery remains independent of reminder recovery. */
      }
    } finally {
      _restoring = false;
    }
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

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
