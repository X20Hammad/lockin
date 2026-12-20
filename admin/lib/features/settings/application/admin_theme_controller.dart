// Theme selection for the separate Admin Web app.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/shared_preferences_provider.dart';

final adminThemeControllerProvider =
    NotifierProvider<AdminThemeController, ThemeMode>(AdminThemeController.new);

class AdminThemeController extends Notifier<ThemeMode> {
  static const _key = 'lockin_admin_theme';

  @override
  ThemeMode build() {
    final value =
        ref.watch(sharedPreferencesProvider).getString(_key) ?? 'system';
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> select(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await ref.read(sharedPreferencesProvider).setString(_key, value);
    state = mode;
  }
}
