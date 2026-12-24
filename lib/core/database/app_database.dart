// Drift database schema, migrations, and SQLite connection setup.

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/enums.dart';
import 'converters/calendar_date_converter.dart';
import 'tables/categories.dart';
import 'tables/commitments.dart';
import 'tables/completions.dart';
import 'tables/daily_top_three.dart';
import 'tables/reminders.dart';
import 'tables/focus_sessions.dart';
import 'tables/weekly_reviews.dart';
import 'tables/weekly_priorities.dart';
import 'tables/xp_events.dart';
import 'tables/achievements.dart';
import 'tables/challenge_completions.dart';
import 'tables/accountability_groups.dart';
import 'tables/accountability_members.dart';
import 'tables/accountability_challenges.dart';
import 'tables/reading_books.dart';
import 'tables/reading_goals.dart';
import 'tables/money_transactions.dart';
import 'tables/money_budgets.dart';
import 'tables/savings_goals.dart';
import 'tables/savings_contributions.dart';
part 'app_database.g.dart';

/// Local database for commitments, completion history, priorities, reminders, and focus sessions.
@DriftDatabase(
  tables: [
    Categories,
    Commitments,
    Completions,
    DailyTopThree,
    Reminders,
    FocusSessions,
    WeeklyReviews,
    WeeklyPriorities,
    XpEvents,
    Achievements,
    ChallengeCompletions,
    AccountabilityGroups,
    AccountabilityMembers,
    AccountabilityChallenges,
    ReadingBooks,
    ReadingGoals,
    MoneyTransactions,
    MoneyBudgets,
    SavingsGoals,
    SavingsContributions,
  ],
)
class AppDatabase extends _$AppDatabase {
  List<TypeConverter<dynamic, dynamic>> get typeConverters => [
    const CalendarDateConverter(),
  ];

  /// Opens the persistent production database.
  AppDatabase() : super(driftDatabase(name: 'lockin'));

  /// Opens a database using a caller-supplied executor, commonly in-memory.
  AppDatabase.forExecutor(super.executor);

  @override
  int get schemaVersion => 12;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes();
      await _createFocusIndex();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(dailyTopThree);
      if (from < 3) await m.createTable(reminders);
      if (from < 4) {
        await m.createTable(focusSessions);
        await _createFocusIndex();
      }
      if (from < 5) await m.createTable(weeklyReviews);
      if (from < 6) await m.createTable(weeklyPriorities);
      if (from >= 4 && from < 7) {
        await m.addColumn(focusSessions, focusSessions.taskTitle);
        await customStatement(
          'UPDATE focus_sessions SET task_title = (SELECT title FROM commitments WHERE commitments.id = focus_sessions.commitment_id) WHERE commitment_id IS NOT NULL',
        );
      }
      if (from < 8) {
        await m.createTable(xpEvents);
        await m.createTable(achievements);
        await m.createTable(challengeCompletions);
      }
      if (from < 9) {
        await m.addColumn(commitments, commitments.plannedStartMinutes);
        await m.addColumn(commitments, commitments.plannedDurationMinutes);
      }
      if (from < 10) {
        await m.createTable(accountabilityGroups);
        await m.createTable(accountabilityMembers);
        await m.createTable(accountabilityChallenges);
      }
      if (from < 11) {
        await m.createTable(readingBooks);
        await m.createTable(readingGoals);
        await m.createTable(moneyTransactions);
        await m.createTable(moneyBudgets);
        await m.createTable(savingsGoals);
        await m.createTable(savingsContributions);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS money_transactions_date ON money_transactions (date)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS savings_contributions_goal ON savings_contributions (goal_id)',
        );
      }
      if (from >= 11 && from < 12) {
        await m.addColumn(moneyTransactions, moneyTransactions.currencyCode);
        await m.addColumn(moneyBudgets, moneyBudgets.currencyCode);
        await m.addColumn(savingsGoals, savingsGoals.currencyCode);
        await customStatement(
          "UPDATE money_transactions SET currency_code = 'PKR' WHERE currency_code IS NULL",
        );
        await customStatement(
          "UPDATE money_budgets SET currency_code = 'PKR' WHERE currency_code IS NULL",
        );
        await customStatement(
          "UPDATE savings_goals SET currency_code = 'PKR' WHERE currency_code IS NULL",
        );
      }
    },
  );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX commitments_category_id ON commitments (category_id)',
    );
    await customStatement(
      'CREATE INDEX commitments_type_status ON commitments (type, status)',
    );
    await customStatement(
      'CREATE INDEX completions_date ON completions (date)',
    );
  }

  Future<void> _createFocusIndex() async {
    await customStatement(
      "CREATE UNIQUE INDEX IF NOT EXISTS focus_single_active ON focus_sessions ((1)) WHERE status IN ('running', 'paused')",
    );
  }
}
