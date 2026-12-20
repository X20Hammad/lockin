// Tests for persistent haptic and reduced-motion preferences.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lockin/core/application/interaction_preferences.dart';
import 'package:lockin/core/providers/shared_preferences_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('interaction preferences persist and update', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    final controller = container.read(interactionPreferencesProvider.notifier);
    expect(
      container.read(interactionPreferencesProvider).hapticsEnabled,
      isTrue,
    );

    await controller.setHaptics(false);
    await controller.setReduceMotion(true);

    expect(preferences.getBool('lockin_haptics_enabled'), isFalse);
    expect(preferences.getBool('lockin_reduce_motion'), isTrue);
    expect(
      container.read(interactionPreferencesProvider).hapticsEnabled,
      isFalse,
    );
    expect(container.read(interactionPreferencesProvider).reduceMotion, isTrue);
  });
}
