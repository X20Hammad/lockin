// Widget tests for the Quiet Ledger Settings screen and its rows.

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lockin/app.dart';
import 'package:lockin/core/application/interaction_preferences.dart';
import 'package:lockin/core/constants/app_constants.dart';
import 'package:lockin/core/database/app_database.dart';
import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/firebase/firebase_status.dart';
import 'package:lockin/core/providers/clock_provider.dart';
import 'package:lockin/core/providers/database_providers.dart';
import 'package:lockin/core/providers/shared_preferences_provider.dart';
import 'package:lockin/core/router/route_names.dart';
import 'package:lockin/core/theme/app_theme.dart';
import 'package:lockin/core/theme/lockin_colors.dart';
import 'package:lockin/core/theme/lockin_dimensions.dart';
import 'package:lockin/core/theme/lockin_layout.dart';
import 'package:lockin/core/theme/lockin_typography.dart';
import 'package:lockin/core/widgets/lockin_components.dart';
import 'package:lockin/core/widgets/lockin_page.dart';
import 'package:lockin/features/auth/data/local_auth_repository.dart';
import 'package:lockin/features/auth/domain/auth_repository.dart';
import 'package:lockin/features/auth/domain/auth_state.dart';
import 'package:lockin/features/auth/domain/lockin_user.dart';
import 'package:lockin/features/settings/data/theme_mode_repository.dart';
import 'package:lockin/features/settings/presentation/settings_screen.dart';
import 'package:lockin/features/settings/presentation/widgets/settings_row.dart';

void main() {
  testWidgets(
    'renders grouped Quiet Ledger Settings rows and controls in both themes',
    (tester) async {
      final semantics = tester.ensureSemantics();

      for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        await _pumpSettings(tester, theme: theme);
        final colors = theme.extension<LockinColors>()!;
        final typography = theme.extension<LockinTypography>()!;

        final page = tester.widget<LockinPage>(find.byType(LockinPage));
        expect(page.contentWidth, LockinPageContentWidth.reading);
        expect(page.bottomClearance, LockinPageBottomClearance.navigation);
        expect(page.header?.title, 'Settings');
        expect(page.header?.overline, isNull);

        final title = tester.widget<Text>(find.text('Settings'));
        expect(title.style?.fontFamily, 'Newsreader');
        expect(title.style?.fontSize, 32);
        expect(title.style?.color, colors.ink);

        expect(find.text('Personalize'), findsNothing);
        expect(find.text('Lockin cloud'), findsNothing);
        expect(find.text('Interface'), findsNothing);
        expect(find.text('Interaction'), findsNothing);
        expect(find.byType(Card), findsNothing);
        expect(find.byType(LockinPanel), findsNothing);
        expect(find.byType(FloatingActionButton), findsNothing);
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration! as BoxDecoration).gradient != null,
          ),
          findsNothing,
        );

        for (final group in const [
          'ACCOUNT',
          'APPEARANCE',
          'MOTION & FEEDBACK',
          'ABOUT',
        ]) {
          final label = tester.widget<Text>(find.text(group));
          expect(
            label.style,
            typography.overline.copyWith(color: colors.inkSecondary),
          );
          expect(
            tester.getSemantics(find.text(group)),
            isSemantics(label: group, isHeader: true),
          );
        }

        for (final key in const [
          'settings-row-sync',
          'settings-row-firebase',
          'settings-row-account',
          'settings-row-profile',
          'settings-row-more-tools',
          'settings-row-accountability',
          'settings-theme-row',
          'settings-row-haptics',
          'settings-row-reduce-motion',
          'settings-row-about',
        ]) {
          final row = find.byKey(ValueKey<String>(key));
          expect(row, findsOneWidget, reason: 'missing $key');
          expect(
            tester.getSize(row).height,
            greaterThanOrEqualTo(LockinDimensions.settingRowMinHeight),
            reason: '$key height',
          );
        }

        expect(find.text('Local / cloud sync'), findsOneWidget);
        expect(find.text('Guest data stays local.'), findsOneWidget);
        final syncTitle = tester.widget<Text>(find.text('Local / cloud sync'));
        expect(syncTitle.style?.fontFamily, 'Archivo');
        expect(syncTitle.style?.fontSize, 16);
        expect(syncTitle.style?.color, colors.ink);
        final syncSubtitle = tester.widget<Text>(
          find.text('Guest data stays local.'),
        );
        expect(syncSubtitle.style?.fontSize, 13);
        expect(syncSubtitle.style?.color, colors.inkSecondary);
        final syncIcon = tester.widget<Icon>(
          find.descendant(
            of: find.byKey(const ValueKey<String>('settings-row-sync')),
            matching: find.byType(Icon),
          ),
        );
        expect(syncIcon.color, colors.inkSecondary);

        expect(find.text('Firebase foundation'), findsOneWidget);
        expect(
          find.text(const FirebaseStatus.configurationRequired().message),
          findsOneWidget,
        );
        final firebaseIcon = tester.widget<Icon>(
          find.descendant(
            of: find.byKey(const ValueKey<String>('settings-row-firebase')),
            matching: find.byType(Icon),
          ),
        );
        expect(firebaseIcon.color, colors.warning);

        expect(find.text('Local mode'), findsOneWidget);
        expect(
          find.text(
            'Your tasks and habits stay on this device. No account is required.',
          ),
          findsOneWidget,
        );
        final login = find.byKey(const ValueKey<String>('settings-login'));
        final signup = find.byKey(const ValueKey<String>('settings-signup'));
        expect(login, findsOneWidget);
        expect(signup, findsOneWidget);
        expect(
          tester.getSize(login).height,
          greaterThanOrEqualTo(LockinDimensions.touchTarget),
        );
        expect(
          tester.getSize(signup).height,
          greaterThanOrEqualTo(LockinDimensions.touchTarget),
        );

        expect(find.text('Profile & personalization'), findsOneWidget);
        expect(
          find.text('Display name, bio, image, goals, and focus preferences'),
          findsOneWidget,
        );
        expect(find.text('More Tools'), findsOneWidget);
        expect(find.text('Study Hub and Money Manager'), findsOneWidget);
        expect(find.text('Accountability groups'), findsOneWidget);
        expect(
          find.text('Local group members and productivity challenges'),
          findsOneWidget,
        );

        expect(find.text('Theme'), findsOneWidget);
        expect(
          find.text(
            'Choose how Lockin looks to maintain focus in any environment.',
          ),
          findsOneWidget,
        );
        final segmented = tester.widget<SegmentedButton<ThemeMode>>(
          find.byKey(const ValueKey<String>('settings-theme-control')),
        );
        expect(segmented.selected, {ThemeMode.system});
        expect(segmented.showSelectedIcon, isFalse);
        expect(
          tester
              .widget<SingleChildScrollView>(
                find.byKey(const ValueKey<String>('settings-theme-scroll')),
              )
              .scrollDirection,
          Axis.horizontal,
        );
        expect(
          tester
              .getSize(
                find.byKey(const ValueKey<String>('settings-theme-control')),
              )
              .height,
          greaterThanOrEqualTo(LockinDimensions.segmentedHeight),
        );

        expect(find.text('Meaningful haptics'), findsOneWidget);
        expect(
          find.text('Feedback for task and habit completions.'),
          findsOneWidget,
        );
        final hapticsSwitch = tester.widget<Switch>(
          find.descendant(
            of: find.byKey(const ValueKey<String>('settings-row-haptics')),
            matching: find.byType(Switch),
          ),
        );
        expect(hapticsSwitch.value, isTrue);
        expect(hapticsSwitch.onChanged, isNotNull);
        expect(
          tester.getSemantics(
            find.byKey(const ValueKey<String>('settings-row-haptics')),
          ),
          isSemantics(
            hasToggledState: true,
            isToggled: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );

        expect(find.text('Reduce motion'), findsOneWidget);
        expect(
          find.text('Minimize transitions and celebratory movement.'),
          findsOneWidget,
        );
        final motionSwitch = tester.widget<Switch>(
          find.descendant(
            of: find.byKey(
              const ValueKey<String>('settings-row-reduce-motion'),
            ),
            matching: find.byType(Switch),
          ),
        );
        expect(motionSwitch.value, isFalse);
        expect(motionSwitch.onChanged, isNotNull);

        expect(find.text(AppConstants.appName), findsOneWidget);
        expect(find.text('Version ${AppConstants.appVersion}'), findsOneWidget);

        final divider = find.byType(SettingsDivider).first;
        final line = tester.widget<ColoredBox>(
          find.descendant(of: divider, matching: find.byType(ColoredBox)),
        );
        expect(line.color, colors.border);
        expect(tester.takeException(), isNull);
      }
      semantics.dispose();
    },
  );

  testWidgets(
    'selects and persists theme modes with one selection haptic and failure copy',
    (tester) async {
      final calls = _recordHaptics(tester);
      final harness = await _pumpSettings(tester, initialThemeMode: 'dark');

      expect(
        tester
            .widget<SegmentedButton<ThemeMode>>(
              find.byKey(const ValueKey<String>('settings-theme-control')),
            )
            .selected,
        {ThemeMode.dark},
      );
      expect(calls, isEmpty);

      await _tapVisible(tester, find.text('Light'));
      expect(
        harness.preferences.getString(AppConstants.themeModeStorageKey),
        'light',
      );
      expect(
        tester
            .widget<SegmentedButton<ThemeMode>>(
              find.byKey(const ValueKey<String>('settings-theme-control')),
            )
            .selected,
        {ThemeMode.light},
      );
      expect(calls, ['HapticFeedbackType.selectionClick']);
      calls.clear();

      await _tapVisible(tester, find.text('Light'));
      expect(calls, isEmpty);
      expect(
        harness.preferences.getString(AppConstants.themeModeStorageKey),
        'light',
      );

      await _tapVisible(tester, find.text('Dark'));
      expect(
        harness.preferences.getString(AppConstants.themeModeStorageKey),
        'dark',
      );
      expect(calls, ['HapticFeedbackType.selectionClick']);
      calls.clear();

      await _tapVisible(tester, find.text('System'));
      expect(
        harness.preferences.getString(AppConstants.themeModeStorageKey),
        'system',
      );
      expect(calls, ['HapticFeedbackType.selectionClick']);
      calls.clear();

      final failing = await _pumpSettings(tester, failThemeSave: true);
      await _tapVisible(tester, find.text('Light'));
      expect(find.text('Could not save the theme preference.'), findsOneWidget);
      expect(
        failing.preferences.getString(AppConstants.themeModeStorageKey),
        'system',
      );
      expect(
        tester
            .widget<SegmentedButton<ThemeMode>>(
              find.byKey(const ValueKey<String>('settings-theme-control')),
            )
            .selected,
        {ThemeMode.system},
      );
      expect(calls, ['HapticFeedbackType.selectionClick']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'persists haptics and reduce motion toggles with preference-aware feedback',
    (tester) async {
      final calls = _recordHaptics(tester);
      final harness = await _pumpSettings(tester);
      final hapticsRow = find.byKey(
        const ValueKey<String>('settings-row-haptics'),
      );
      final motionRow = find.byKey(
        const ValueKey<String>('settings-row-reduce-motion'),
      );

      await _tapVisible(tester, hapticsRow);
      expect(harness.preferences.getBool('lockin_haptics_enabled'), isFalse);
      expect(
        tester
            .widget<Switch>(
              find.descendant(of: hapticsRow, matching: find.byType(Switch)),
            )
            .value,
        isFalse,
      );
      expect(calls, isEmpty);

      await _tapVisible(tester, hapticsRow);
      expect(harness.preferences.getBool('lockin_haptics_enabled'), isTrue);
      expect(
        tester
            .widget<Switch>(
              find.descendant(of: hapticsRow, matching: find.byType(Switch)),
            )
            .value,
        isTrue,
      );
      expect(calls, ['HapticFeedbackType.mediumImpact']);
      calls.clear();

      await _tapVisible(tester, motionRow);
      expect(harness.preferences.getBool('lockin_reduce_motion'), isTrue);
      expect(
        tester
            .widget<Switch>(
              find.descendant(of: motionRow, matching: find.byType(Switch)),
            )
            .value,
        isTrue,
      );
      expect(calls, ['HapticFeedbackType.selectionClick']);
      calls.clear();

      await _tapVisible(tester, motionRow);
      expect(harness.preferences.getBool('lockin_reduce_motion'), isFalse);
      expect(
        tester
            .widget<Switch>(
              find.descendant(of: motionRow, matching: find.byType(Switch)),
            )
            .value,
        isFalse,
      );
      expect(calls, ['HapticFeedbackType.selectionClick']);
      calls.clear();

      await _tapVisible(tester, hapticsRow);
      expect(harness.preferences.getBool('lockin_haptics_enabled'), isFalse);
      expect(calls, isEmpty);
      await _tapVisible(tester, motionRow);
      expect(harness.preferences.getBool('lockin_reduce_motion'), isTrue);
      expect(calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'disables Reduce motion when the OS animation setting is active',
    (tester) async {
      final calls = _recordHaptics(tester);
      final harness = await _pumpSettings(tester, osDisableAnimations: true);
      final motionRow = find.byKey(
        const ValueKey<String>('settings-row-reduce-motion'),
      );
      final motionSwitch = tester.widget<Switch>(
        find.descendant(of: motionRow, matching: find.byType(Switch)),
      );

      expect(motionSwitch.value, isTrue);
      expect(motionSwitch.onChanged, isNull);
      expect(
        tester.getSemantics(motionRow),
        isSemantics(
          hasToggledState: true,
          isToggled: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );

      await tester.tap(motionRow, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(harness.preferences.getBool('lockin_reduce_motion'), isFalse);
      expect(calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'keeps persisted Reduce motion editable when disableAnimations comes from the preference',
    (tester) async {
      final calls = _recordHaptics(tester);
      final harness = await _pumpSettings(tester, reduceMotion: true);
      final motionRow = find.byKey(
        const ValueKey<String>('settings-row-reduce-motion'),
      );

      var motionSwitch = tester.widget<Switch>(
        find.descendant(of: motionRow, matching: find.byType(Switch)),
      );
      expect(motionSwitch.value, isTrue);
      expect(motionSwitch.onChanged, isNotNull);

      await _tapVisible(tester, motionRow);
      expect(harness.preferences.getBool('lockin_reduce_motion'), isFalse);
      motionSwitch = tester.widget<Switch>(
        find.descendant(of: motionRow, matching: find.byType(Switch)),
      );
      expect(motionSwitch.value, isFalse);
      expect(motionSwitch.onChanged, isNotNull);
      expect(calls, ['HapticFeedbackType.selectionClick']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'navigates guest account, link, and auth rows with single light haptics',
    (tester) async {
      final calls = _recordHaptics(tester);
      final harness = await _pumpSettings(tester);

      await _openAndReturn(
        tester,
        harness.router,
        find.byKey(const ValueKey<String>('settings-row-profile')),
        'Profile destination',
        calls,
      );
      await _openAndReturn(
        tester,
        harness.router,
        find.byKey(const ValueKey<String>('settings-row-more-tools')),
        'More Tools destination',
        calls,
      );
      await _openAndReturn(
        tester,
        harness.router,
        find.byKey(const ValueKey<String>('settings-row-accountability')),
        'Accountability destination',
        calls,
      );
      await _openAndReturn(
        tester,
        harness.router,
        find.byKey(const ValueKey<String>('settings-login')),
        'Login destination',
        calls,
      );
      await _openAndReturn(
        tester,
        harness.router,
        find.byKey(const ValueKey<String>('settings-signup')),
        'Signup destination',
        calls,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'shows authenticated account details and signs out with one light haptic',
    (tester) async {
      final calls = _recordHaptics(tester);
      final harness = await _pumpSettings(
        tester,
        user: const LockinUser(
          id: 'user-1',
          email: 'ada@example.com',
          displayName: 'Ada Lovelace',
        ),
      );

      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.text('Authenticated account'), findsOneWidget);
      expect(find.text('Local mode'), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('settings-login')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('settings-signup')),
        findsNothing,
      );

      await _tapVisible(
        tester,
        find.byKey(const ValueKey<String>('settings-logout')),
      );
      expect(harness.authRepository?.signedOut, isTrue);
      expect(calls, ['HapticFeedbackType.lightImpact']);
      expect(find.text('Local mode'), findsOneWidget);
      expect(find.text('Ada Lovelace'), findsNothing);
      calls.clear();

      await _pumpSettings(
        tester,
        user: const LockinUser(id: 'user-2', email: 'grace@example.com'),
      );
      expect(find.text('grace@example.com'), findsOneWidget);
      expect(calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('suppresses Settings haptics when the preference is disabled', (
    tester,
  ) async {
    final calls = _recordHaptics(tester);
    final harness = await _pumpSettings(tester, hapticsEnabled: false);

    await _tapVisible(tester, find.text('Light'));
    expect(
      harness.preferences.getString(AppConstants.themeModeStorageKey),
      'light',
    );
    expect(calls, isEmpty);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('settings-row-reduce-motion')),
    );
    expect(harness.preferences.getBool('lockin_reduce_motion'), isTrue);
    expect(calls, isEmpty);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey<String>('settings-row-profile')),
    );
    expect(find.text('Profile destination'), findsOneWidget);
    expect(calls, isEmpty);
    harness.router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits 320px at 200% text in both themes and caps reading width', (
    tester,
  ) async {
    const rowKeys = [
      'settings-row-sync',
      'settings-row-firebase',
      'settings-row-account',
      'settings-row-profile',
      'settings-row-more-tools',
      'settings-row-accountability',
      'settings-theme-row',
      'settings-row-haptics',
      'settings-row-reduce-motion',
      'settings-row-about',
    ];
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await _pumpSettings(
        tester,
        theme: theme,
        size: const Size(320, 640),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);

      for (final key in rowKeys) {
        final row = find.byKey(ValueKey<String>(key));
        expect(row, findsOneWidget, reason: 'missing $key');
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        expect(row, findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'overflow at $key');
      }

      final signup = find.byKey(const ValueKey<String>('settings-signup'));
      await tester.ensureVisible(signup);
      await tester.pumpAndSettle();
      expect(signup, findsOneWidget);
      expect(tester.takeException(), isNull);

      expect(
        tester
            .widget<SingleChildScrollView>(
              find.byKey(const ValueKey<String>('settings-theme-scroll')),
            )
            .scrollDirection,
        Axis.horizontal,
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey<String>('settings-row-haptics')))
            .height,
        greaterThanOrEqualTo(LockinDimensions.settingRowMinHeight),
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey<String>('settings-row-profile')))
            .height,
        greaterThanOrEqualTo(LockinDimensions.settingRowMinHeight),
      );
      expect(tester.takeException(), isNull);
    }

    await _pumpSettings(tester, size: const Size(1024, 800));
    final content = tester.widget<ConstrainedBox>(
      find.byKey(const ValueKey<String>('lockin_page_content')),
    );
    expect(content.constraints.maxWidth, LockinLayout.readingMaxWidth);
    expect(
      tester
          .getSize(find.byKey(const ValueKey<String>('lockin_page_content')))
          .width,
      LockinLayout.readingMaxWidth,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'starts in guest mode with Firebase unavailable and shows sync status in Settings',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final database = AppDatabase.forExecutor(NativeDatabase.memory());
      await database.customSelect('SELECT 1').get();
      addTearDown(database.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            appDatabaseProvider.overrideWithValue(database),
            clockProvider.overrideWithValue(
              _FixedClock(DateTime.utc(2026, 12, 24)),
            ),
            firebaseStatusProvider.overrideWithValue(
              const FirebaseStatus.configurationRequired(),
            ),
          ],
          child: const LockinApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      final settingsTab = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      );
      expect(settingsTab, findsOneWidget);
      await tester.tap(settingsTab);
      await _pumpFrames(tester);

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(
        tester.widget<LockinPage>(find.byType(LockinPage)).header?.title,
        'Settings',
      );
      expect(find.text('Local / cloud sync'), findsOneWidget);
      expect(find.text('Guest data stays local.'), findsOneWidget);
      expect(find.text('Firebase foundation'), findsOneWidget);
      const expectedFirebase = FirebaseStatus.configurationRequired();
      expect(find.text(expectedFirebase.message), findsOneWidget);
      expect(find.text('Local mode'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    },
  );
}

class _Harness {
  const _Harness({
    required this.router,
    required this.preferences,
    this.authRepository,
  });

  final GoRouter router;
  final SharedPreferences preferences;
  final _FakeAuthRepository? authRepository;
}

Future<_Harness> _pumpSettings(
  WidgetTester tester, {
  ThemeData? theme,
  Size size = const Size(400, 800),
  double textScale = 1,
  bool hapticsEnabled = true,
  bool reduceMotion = false,
  String initialThemeMode = 'system',
  bool osDisableAnimations = false,
  bool failThemeSave = false,
  LockinUser? user,
  List<Override> extraOverrides = const [],
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  SharedPreferences.setMockInitialValues({
    AppConstants.themeModeStorageKey: initialThemeMode,
    'lockin_haptics_enabled': hapticsEnabled,
    'lockin_reduce_motion': reduceMotion,
  });
  final preferences = await SharedPreferences.getInstance();
  if (osDisableAnimations) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  _FakeAuthRepository? authRepository;
  if (user != null) {
    authRepository = _FakeAuthRepository(
      LockinAuthState(mode: AuthMode.authenticated, user: user),
    );
  }
  await tester.binding.setSurfaceSize(size);
  final router = GoRouter(
    initialLocation: RoutePaths.settings,
    routes: [
      GoRoute(
        path: RoutePaths.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const _Destination('Login destination'),
      ),
      GoRoute(
        path: RoutePaths.signUp,
        builder: (context, state) => const _Destination('Signup destination'),
      ),
      GoRoute(
        path: RoutePaths.profile,
        builder: (context, state) => const _Destination('Profile destination'),
      ),
      GoRoute(
        path: RoutePaths.moreTools,
        builder: (context, state) =>
            const _Destination('More Tools destination'),
      ),
      GoRoute(
        path: RoutePaths.accountability,
        builder: (context, state) =>
            const _Destination('Accountability destination'),
      ),
    ],
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    router.dispose();
    await tester.binding.setSurfaceSize(null);
  });

  await tester.pumpWidget(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        firebaseStatusProvider.overrideWithValue(
          const FirebaseStatus.configurationRequired(),
        ),
        if (failThemeSave)
          themeModeRepositoryProvider.overrideWithValue(
            _FailingThemeRepository(preferences),
          ),
        if (authRepository != null)
          authRepositoryProvider.overrideWithValue(authRepository),
        ...extraOverrides,
      ],
      child: _SettingsTestApp(
        router: router,
        theme: theme ?? AppTheme.lightTheme,
        size: size,
        textScale: textScale,
        osDisableAnimations: osDisableAnimations,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Harness(
    router: router,
    preferences: preferences,
    authRepository: authRepository,
  );
}

class _SettingsTestApp extends ConsumerWidget {
  const _SettingsTestApp({
    required this.router,
    required this.theme,
    required this.size,
    required this.textScale,
    required this.osDisableAnimations,
  });

  final GoRouter router;
  final ThemeData theme;
  final Size size;
  final double textScale;
  final bool osDisableAnimations;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reduceMotion = ref.watch(interactionPreferencesProvider).reduceMotion;
    return MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
        disableAnimations: osDisableAnimations || reduceMotion,
      ),
      child: MaterialApp.router(
        theme: theme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        themeAnimationDuration: Duration.zero,
        routerConfig: router,
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination(this.label);

  final String label;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(label)));
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this._initial);

  LockinAuthState _initial;
  bool signedOut = false;

  @override
  LockinAuthState getInitialState() => _initial;

  @override
  Stream<LockinAuthState> authStateChanges() =>
      const Stream<LockinAuthState>.empty();

  @override
  Future<void> continueAsGuest() async {
    _initial = LockinAuthState.guest;
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
    _initial = LockinAuthState.guest;
  }

  @override
  Future<LockinUser> signIn({
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<LockinUser> signUp({
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<void> sendPasswordReset({required String email}) async {}

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<LockinUser?> refreshEmailVerification() async => null;

  @override
  Future<void> migrateGuestDataForUser({required LockinUser user}) async {}
}

class _FailingThemeRepository extends ThemeModeRepository {
  const _FailingThemeRepository(super.preferences);

  @override
  Future<bool> setThemeMode(ThemeMode themeMode) async => false;
}

class _FixedClock implements Clock {
  const _FixedClock(this.instant);

  final DateTime instant;

  @override
  DateTime now() => instant;
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openAndReturn(
  WidgetTester tester,
  GoRouter router,
  Finder trigger,
  String destination,
  List<String> calls,
) async {
  await _tapVisible(tester, trigger);
  expect(find.text(destination), findsOneWidget);
  expect(calls, ['HapticFeedbackType.lightImpact']);
  calls.clear();
  expect(router.canPop(), isTrue);
  router.pop();
  await tester.pumpAndSettle();
  expect(find.byType(SettingsScreen), findsOneWidget);
}

List<String> _recordHaptics(WidgetTester tester) {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        calls.add(call.arguments as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}
