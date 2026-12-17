// Tests for safe money parsing and currency-separated calculations.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/features/money_manager/data/money_manager_repository.dart';
import 'package:lockin/features/money_manager/domain/money_models.dart';

void main() {
  test('money input is parsed into exact minor units', () {
    expect(MoneyCalculations.parseMinorAmount('1250'), 125000);
    expect(MoneyCalculations.parseMinorAmount('1250.50'), 125050);
    expect(MoneyCalculations.parseMinorAmount('0.01'), 1);
    expect(MoneyCalculations.parseMinorAmount('-5'), isNull);
    expect(MoneyCalculations.parseMinorAmount('1.234'), isNull);
  });

  test('income, expense, and balance use integer minor units', () {
    final now = DateTime.utc(2026, 12, 17);
    final transactions = [
      MoneyTransaction(
        id: 'income',
        type: MoneyTransactionType.income,
        amountMinor: 125050,
        category: 'Salary',
        date: now,
        createdAt: now,
        updatedAt: now,
        currencyCode: 'PKR',
      ),
      MoneyTransaction(
        id: 'expense',
        type: MoneyTransactionType.expense,
        amountMinor: 2550,
        category: 'Food',
        date: now,
        createdAt: now,
        updatedAt: now,
        currencyCode: 'PKR',
      ),
    ];

    expect(MoneyCalculations.income(transactions), 125050);
    expect(MoneyCalculations.expenses(transactions), 2550);
    expect(MoneyCalculations.balance(transactions), 122500);
  });
}
