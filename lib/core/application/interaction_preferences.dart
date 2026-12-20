// Persisted interaction preferences for haptics and reduced-motion mode.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/shared_preferences_provider.dart';

final interactionPreferencesProvider =
    NotifierProvider<InteractionPreferencesController, InteractionPreferences>(
      InteractionPreferencesController.new,
    );

final class InteractionPreferences {
  const InteractionPreferences({
    this.hapticsEnabled = true,
    this.reduceMotion = false,
  });

  final bool hapticsEnabled;
  final bool reduceMotion;

  InteractionPreferences copyWith({bool? hapticsEnabled, bool? reduceMotion}) =>
      InteractionPreferences(
        hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
        reduceMotion: reduceMotion ?? this.reduceMotion,
      );
}

class InteractionPreferencesController
    extends Notifier<InteractionPreferences> {
  static const _hapticsKey = 'lockin_haptics_enabled';
  static const _reduceMotionKey = 'lockin_reduce_motion';

  @override
  InteractionPreferences build() {
    final preferences = ref.watch(sharedPreferencesProvider);
    return InteractionPreferences(
      hapticsEnabled: preferences.getBool(_hapticsKey) ?? true,
      reduceMotion: preferences.getBool(_reduceMotionKey) ?? false,
    );
  }

  Future<void> setHaptics(bool enabled) async {
    await ref.read(sharedPreferencesProvider).setBool(_hapticsKey, enabled);
    state = state.copyWith(hapticsEnabled: enabled);
  }

  Future<void> setReduceMotion(bool enabled) async {
    await ref
        .read(sharedPreferencesProvider)
        .setBool(_reduceMotionKey, enabled);
    state = state.copyWith(reduceMotion: enabled);
  }
}
