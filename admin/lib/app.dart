// Root application widget for the separate Lockin Admin Web app.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/admin_theme.dart';
import 'features/settings/application/admin_theme_controller.dart';

class LockinAdminApp extends ConsumerWidget {
  const LockinAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(adminRouterProvider);
    final themeMode = ref.watch(adminThemeControllerProvider);
    return MaterialApp.router(
      title: 'Lockin Admin',
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.light,
      darkTheme: AdminTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
