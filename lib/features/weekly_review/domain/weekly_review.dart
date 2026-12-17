// Locally saved reflection text for a Monday-start review week.

import 'package:flutter/foundation.dart';

import '../../../core/domain/calendar_date.dart';

/// A user's saved reflection for one calendar week.
@immutable
final class WeeklyReview {
  /// Creates a review value.
  const WeeklyReview({
    required this.id,
    required this.weekStart,
    required this.wins,
    required this.improvements,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Review UUID.
  final String id;

  /// Monday identifier for the review week.
  final CalendarDate weekStart;

  /// User-authored wins.
  final String wins;

  /// User-authored improvement notes.
  final String improvements;

  /// Creation instant in UTC.
  final DateTime createdAt;

  /// Last update instant in UTC.
  final DateTime updatedAt;
}

/// A user-authored priority for the week after its parent review.
@immutable
final class WeeklyPriority {
  /// Creates a weekly priority.
  const WeeklyPriority({
    required this.id,
    required this.reviewId,
    required this.title,
    required this.completed,
    required this.position,
  });

  /// Priority UUID.
  final String id;

  /// Parent weekly review UUID.
  final String reviewId;

  /// Priority text.
  final String title;

  /// Whether the user marked it completed.
  final bool completed;

  /// Display order within the review.
  final int position;
}
