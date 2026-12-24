// Widget tests verifying the navigation shell and tab switching behaviors.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:lockin/app.dart';
import 'package:lockin/core/database/app_database.dart';
import 'package:lockin/core/domain/clock.dart';
import 'package:lockin/core/firebase/firebase_status.dart';
import 'package:lockin/core/providers/clock_provider.dart';
import 'package:lockin/core/providers/database_providers.dart';
import 'package:lockin/core/providers/shared_preferences_provider.dart';
import 'package:lockin/core/widgets/lockin_page.dart';
import 'package:lockin/features/habits/presentation/habits_screen.dart';
import 'package:lockin/features/settings/presentation/settings_screen.dart';
import 'package:lockin/features/stats/presentation/stats_screen.dart';
import 'package:lockin/features/tasks/presentation/tasks_screen.dart';
import 'package:lockin/features/today/presentation/today_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'verifies 5 navigation destinations exist and tabs navigate correctly',
    (WidgetTester tester) async {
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
              _WidgetClock(DateTime.utc(2025, 1, 1)),
            ),
            firebaseStatusProvider.overrideWithValue(
              const FirebaseStatus.configurationRequired(),
            ),
          ],
          child: const LockinApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Verify all 5 navigation destinations exist in the NavigationBar
      final navigationBarFinder = find.byType(NavigationBar);
      expect(navigationBarFinder, findsOneWidget);

      final todayTab = find.descendant(
        of: navigationBarFinder,
        matching: find.text('Today'),
      );
      final tasksTab = find.descendant(
        of: navigationBarFinder,
        matching: find.text('Tasks'),
      );
      final habitsTab = find.descendant(
        of: navigationBarFinder,
        matching: find.text('Habits'),
      );
      final statsTab = find.descendant(
        of: navigationBarFinder,
        matching: find.text('Stats'),
      );
      final settingsTab = find.descendant(
        of: navigationBarFinder,
        matching: find.text('Settings'),
      );

      expect(todayTab, findsOneWidget);
      expect(tasksTab, findsOneWidget);
      expect(habitsTab, findsOneWidget);
      expect(statsTab, findsOneWidget);
      expect(settingsTab, findsOneWidget);

      // 1. Initial screen should be Today
      expect(find.byType(TodayScreen), findsOneWidget);
      final shellSize = tester.getSize(find.byType(Scaffold).first);
      final navRect = tester.getRect(navigationBarFinder);
      expect(navRect.top, greaterThan(shellSize.height / 2));
      expect(navRect.bottom, lessThanOrEqualTo(shellSize.height));
      expect(tester.getSize(find.byType(TodayScreen)).height, greaterThan(0));

      // 2. Navigate to Tasks tab
      await tester.tap(tasksTab);
      await _pumpTab(tester);
      expect(find.byType(TasksScreen), findsOneWidget);
      expect(
        tester.widget<LockinPage>(find.byType(LockinPage)).header?.title,
        'Tasks',
      );

      // 3. Navigate to Habits tab
      await tester.tap(habitsTab);
      await _pumpTab(tester);
      expect(find.byType(HabitsScreen), findsOneWidget);
      expect(
        tester.widget<LockinPage>(find.byType(LockinPage)).header?.title,
        'Habits',
      );

      // 4. Navigate to Stats tab
      await tester.tap(statsTab);
      await _pumpTab(tester);
      expect(find.byType(StatsScreen), findsOneWidget);
      expect(
        tester.widget<LockinPage>(find.byType(LockinPage)).header?.title,
        'Stats',
      );

      // 5. Navigate to Settings tab
      await tester.tap(settingsTab);
      await _pumpTab(tester);
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(
        tester.widget<LockinPage>(find.byType(LockinPage)).header?.title,
        'Settings',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    },
  );
}

final class _WidgetClock implements Clock {
  const _WidgetClock(this.instant);
  final DateTime instant;
  @override
  DateTime now() => instant;
}

Future<void> _pumpTab(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}
