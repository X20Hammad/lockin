// Drift repository for private, offline personal finance records.

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/shared_preferences_provider.dart';
import '../../../core/domain/clock.dart';
import '../domain/money_models.dart';

final moneyManagerRepositoryProvider = Provider<MoneyManagerRepository>((ref) {
  return MoneyManagerRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  );
});

final moneyTransactionsProvider = StreamProvider<List<MoneyTransaction>>(
  (ref) => ref.watch(moneyManagerRepositoryProvider).watchTransactions(),
);

final savingsGoalsProvider = StreamProvider<List<SavingsGoal>>(
  (ref) => ref.watch(moneyManagerRepositoryProvider).watchSavingsGoals(),
);

final moneyBudgetsProvider = StreamProvider<List<MoneyBudget>>(
  (ref) => ref.watch(moneyManagerRepositoryProvider).watchBudgets(),
);

final moneyCurrencyProvider = NotifierProvider<MoneyCurrencyNotifier, String>(
  MoneyCurrencyNotifier.new,
);

class MoneyCurrencyNotifier extends Notifier<String> {
  static const _key = 'lockin_money_currency';

  @override
  String build() =>
      ref.watch(sharedPreferencesProvider).getString(_key) ?? 'PKR';

  Future<void> select(String currency) async {
    await ref.watch(sharedPreferencesProvider).setString(_key, currency);
    state = currency;
  }
}

abstract interface class MoneyCalculations {
  static int? parseMinorAmount(String input) {
    final value = input.trim();
    if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(value)) return null;
    final parts = value.split('.');
    final whole = int.tryParse(parts.first);
    if (whole == null) return null;
    final fraction = parts.length == 1
        ? 0
        : int.parse(parts[1].padRight(2, '0'));
    return whole * 100 + fraction;
  }

  static int income(List<MoneyTransaction> transactions) => transactions
      .where((item) => item.type == MoneyTransactionType.income)
      .fold(0, (sum, item) => sum + item.amountMinor);

  static int expenses(List<MoneyTransaction> transactions) => transactions
      .where((item) => item.type == MoneyTransactionType.expense)
      .fold(0, (sum, item) => sum + item.amountMinor);

  static int balance(List<MoneyTransaction> transactions) =>
      income(transactions) - expenses(transactions);

  static String monthKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}';
}

final class MoneyManagerRepository {
  MoneyManagerRepository(this.database, this.clock);

  final AppDatabase database;
  final Clock clock;
  static const Uuid _uuid = Uuid();

  static const expenseCategories = <String>[
    'Food',
    'Transport',
    'Shopping',
    'Education',
    'Entertainment',
    'Health',
    'Bills',
    'Other',
  ];

  static const incomeCategories = <String>[
    'Salary',
    'Allowance',
    'Freelance',
    'Gift',
    'Other',
  ];

  Stream<List<MoneyTransaction>> watchTransactions() {
    final query = database.select(database.moneyTransactions)
      ..orderBy([(row) => OrderingTerm.desc(row.date)]);
    return query.watch().map(
      (rows) => rows.map(_mapTransaction).toList(growable: false),
    );
  }

  MoneyTransaction _mapTransaction(MoneyTransactionRow row) {
    final date = DateTime.parse('${row.date}T00:00:00Z');
    return MoneyTransaction(
      id: row.id,
      type: row.type == 'income'
          ? MoneyTransactionType.income
          : MoneyTransactionType.expense,
      amountMinor: row.amountMinor,
      category: row.category,
      date: date,
      description: row.description,
      createdAt: row.createdAt.toUtc(),
      updatedAt: row.updatedAt.toUtc(),
      currencyCode: row.currencyCode,
    );
  }

  Future<void> createTransaction({
    required MoneyTransactionType type,
    required int amountMinor,
    required String category,
    required DateTime date,
    String? description,
    required String currencyCode,
  }) async {
    if (amountMinor <= 0) {
      throw ArgumentError('Transaction amount must be greater than zero.');
    }
    final now = clock.now().toUtc();
    await database
        .into(database.moneyTransactions)
        .insert(
          MoneyTransactionsCompanion.insert(
            id: _uuid.v4(),
            type: type == MoneyTransactionType.income ? 'income' : 'expense',
            amountMinor: amountMinor,
            category: category,
            date:
                '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
            description: Value(
              description?.trim().isEmpty == true ? null : description?.trim(),
            ),
            createdAt: now,
            updatedAt: now,
            currencyCode: Value(currencyCode),
          ),
        );
  }

  Future<void> updateTransaction(
    MoneyTransaction transaction, {
    required MoneyTransactionType type,
    required int amountMinor,
    required String category,
    required DateTime date,
    String? description,
    required String currencyCode,
  }) async {
    if (amountMinor <= 0) {
      throw ArgumentError('Transaction amount must be greater than zero.');
    }
    await (database.update(
      database.moneyTransactions,
    )..where((row) => row.id.equals(transaction.id))).write(
      MoneyTransactionsCompanion(
        type: Value(type == MoneyTransactionType.income ? 'income' : 'expense'),
        amountMinor: Value(amountMinor),
        category: Value(category),
        date: Value(
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        ),
        description: Value(
          description?.trim().isEmpty == true ? null : description?.trim(),
        ),
        updatedAt: Value(clock.now().toUtc()),
        currencyCode: Value(currencyCode),
      ),
    );
  }

  Future<void> deleteTransaction(String id) async {
    await (database.delete(
      database.moneyTransactions,
    )..where((row) => row.id.equals(id))).go();
  }

  Future<void> setBudget({
    required String monthKey,
    required int limitMinor,
    required String currencyCode,
  }) async {
    if (limitMinor <= 0) {
      throw ArgumentError('Monthly budget must be greater than zero.');
    }
    await database
        .into(database.moneyBudgets)
        .insertOnConflictUpdate(
          MoneyBudgetsCompanion(
            monthKey: Value(monthKey),
            limitMinor: Value(limitMinor),
            currencyCode: Value(currencyCode),
            updatedAt: Value(clock.now().toUtc()),
          ),
        );
  }

  Future<int?> getBudget(String monthKey, {String? currencyCode}) async {
    final row =
        await (database.select(database.moneyBudgets)..where(
              (table) =>
                  table.monthKey.equals(monthKey) &
                  (currencyCode == null
                      ? const Constant(true)
                      : table.currencyCode.equals(currencyCode)),
            ))
            .getSingleOrNull();
    return row?.limitMinor;
  }

  Stream<List<MoneyBudget>> watchBudgets() {
    final query = database.select(database.moneyBudgets)
      ..orderBy([(row) => OrderingTerm.desc(row.monthKey)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => MoneyBudget(
              monthKey: row.monthKey,
              limitMinor: row.limitMinor,
              currencyCode: row.currencyCode,
            ),
          )
          .toList(growable: false),
    );
  }

  Stream<List<SavingsGoal>> watchSavingsGoals() {
    final query = database.select(database.savingsGoals)
      ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => SavingsGoal(
              id: row.id,
              title: row.title,
              targetMinor: row.targetMinor,
              targetDate: row.targetDate == null
                  ? null
                  : DateTime.parse('${row.targetDate}T00:00:00Z'),
              description: row.description,
              createdAt: row.createdAt.toUtc(),
              updatedAt: row.updatedAt.toUtc(),
              currencyCode: row.currencyCode,
            ),
          )
          .toList(growable: false),
    );
  }

  Stream<List<SavingsContribution>> watchContributions(String goalId) {
    final query = database.select(database.savingsContributions)
      ..where((row) => row.goalId.equals(goalId))
      ..orderBy([(row) => OrderingTerm.desc(row.date)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => SavingsContribution(
              id: row.id,
              goalId: row.goalId,
              amountMinor: row.amountMinor,
              date: DateTime.parse('${row.date}T00:00:00Z'),
              note: row.note,
              createdAt: row.createdAt.toUtc(),
            ),
          )
          .toList(growable: false),
    );
  }

  Future<int> contributedAmount(String goalId) async {
    final rows = await (database.select(
      database.savingsContributions,
    )..where((row) => row.goalId.equals(goalId))).get();
    return rows.fold<int>(0, (sum, row) => sum + row.amountMinor);
  }

  Future<void> createSavingsGoal({
    required String title,
    required int targetMinor,
    DateTime? targetDate,
    String? description,
    required String currencyCode,
  }) async {
    if (title.trim().isEmpty) {
      throw ArgumentError('Enter a savings goal name.');
    }
    if (targetMinor <= 0) {
      throw ArgumentError('Savings target must be greater than zero.');
    }
    final now = clock.now().toUtc();
    await database
        .into(database.savingsGoals)
        .insert(
          SavingsGoalsCompanion.insert(
            id: _uuid.v4(),
            title: title.trim(),
            targetMinor: targetMinor,
            targetDate: Value(
              targetDate == null
                  ? null
                  : '${targetDate.year.toString().padLeft(4, '0')}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}',
            ),
            description: Value(
              description?.trim().isEmpty == true ? null : description?.trim(),
            ),
            createdAt: now,
            updatedAt: now,
            currencyCode: Value(currencyCode),
          ),
        );
  }

  Future<void> deleteSavingsGoal(String id) async {
    await (database.delete(
      database.savingsGoals,
    )..where((row) => row.id.equals(id))).go();
  }

  Future<void> updateSavingsGoal(
    SavingsGoal goal, {
    required String title,
    required int targetMinor,
    DateTime? targetDate,
    String? description,
  }) async {
    if (title.trim().isEmpty) {
      throw ArgumentError('Enter a savings goal name.');
    }
    if (targetMinor <= 0) {
      throw ArgumentError('Savings target must be greater than zero.');
    }
    await (database.update(
      database.savingsGoals,
    )..where((row) => row.id.equals(goal.id))).write(
      SavingsGoalsCompanion(
        title: Value(title.trim()),
        targetMinor: Value(targetMinor),
        targetDate: Value(
          targetDate == null
              ? null
              : '${targetDate.year.toString().padLeft(4, '0')}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}',
        ),
        description: Value(
          description?.trim().isEmpty == true ? null : description?.trim(),
        ),
        updatedAt: Value(clock.now().toUtc()),
      ),
    );
  }

  Future<void> addContribution({
    required String goalId,
    required int amountMinor,
    required DateTime date,
    String? note,
  }) async {
    if (amountMinor <= 0) {
      throw ArgumentError('Contribution must be greater than zero.');
    }
    await database
        .into(database.savingsContributions)
        .insert(
          SavingsContributionsCompanion.insert(
            id: _uuid.v4(),
            goalId: goalId,
            amountMinor: amountMinor,
            date:
                '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
            note: Value(note?.trim().isEmpty == true ? null : note?.trim()),
            createdAt: clock.now().toUtc(),
          ),
        );
  }
}
