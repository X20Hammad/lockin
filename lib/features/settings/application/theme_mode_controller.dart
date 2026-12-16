// State controller for managing application theme mode.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/theme_mode_repository.dart';

/// Provider for managing and observing the active [ThemeMode].
final themeModeControllerProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

/// Controller managing the application's [ThemeMode] state and persistence.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ref.watch(themeModeRepositoryProvider).getThemeMode();
  }

  /// Updates active theme mode and persists choice to storage.
  Future<bool> setThemeMode(ThemeMode mode) async {
    if (state == mode) return true;
    try {
      final saved = await ref
          .read(themeModeRepositoryProvider)
          .setThemeMode(mode);
      if (!saved) return false;
      state = mode;
      return true;
    } catch (_) {
      return false;
    }
  }
}
