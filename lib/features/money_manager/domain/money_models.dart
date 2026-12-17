// Offline money-manager domain models using integer minor currency units.

import 'package:flutter/foundation.dart';

enum MoneyTransactionType { income, expense }

@immutable
final class MoneyTransaction {
  const MoneyTransaction({
    required this.id,
    required this.type,
    required this.amountMinor,
    required this.category,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    required this.currencyCode,
    this.description,
  });

  final String id;
  final MoneyTransactionType type;
  final int amountMinor;
  final String category;
  final DateTime date;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String currencyCode;
}

@immutable
final class MoneyBudget {
  const MoneyBudget({
    required this.monthKey,
    required this.limitMinor,
    required this.currencyCode,
  });

  final String monthKey;
  final int limitMinor;
  final String currencyCode;
}

@immutable
final class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.title,
    required this.targetMinor,
    required this.createdAt,
    required this.updatedAt,
    required this.currencyCode,
    this.targetDate,
    this.description,
  });

  final String id;
  final String title;
  final int targetMinor;
  final DateTime? targetDate;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String currencyCode;
}

@immutable
final class SavingsContribution {
  const SavingsContribution({
    required this.id,
    required this.goalId,
    required this.amountMinor,
    required this.date,
    required this.createdAt,
    this.note,
  });

  final String id;
  final String goalId;
  final int amountMinor;
  final DateTime date;
  final String? note;
  final DateTime createdAt;
}
