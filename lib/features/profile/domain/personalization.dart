// Local productivity preference domain model.

import 'package:flutter/foundation.dart';

@immutable
final class Personalization {
  /// Creates local productivity preferences.
  const Personalization({
    this.productivityGoal = '',
    this.preferredFocusMinutes = 25,
    this.dailyTaskGoal = 3,
  });

  final String productivityGoal;
  final int preferredFocusMinutes;
  final int dailyTaskGoal;

  Personalization copyWith({
    String? productivityGoal,
    int? preferredFocusMinutes,
    int? dailyTaskGoal,
  }) {
    return Personalization(
      productivityGoal: productivityGoal ?? this.productivityGoal,
      preferredFocusMinutes:
          preferredFocusMinutes ?? this.preferredFocusMinutes,
      dailyTaskGoal: dailyTaskGoal ?? this.dailyTaskGoal,
    );
  }
}
