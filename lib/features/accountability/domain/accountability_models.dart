// Local accountability group and challenge domain models.

import 'package:flutter/foundation.dart';

@immutable
final class AccountabilityGroup {
  const AccountabilityGroup({
    required this.id,
    required this.name,
    this.description,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String? description;
  final DateTime createdAt;
}

@immutable
final class AccountabilityMember {
  const AccountabilityMember({
    required this.id,
    required this.groupId,
    required this.displayName,
    required this.role,
  });

  final String id;
  final String groupId;
  final String displayName;
  final String role;
}

enum ChallengeMetric { tasks, habitDays, focusMinutes }

@immutable
final class AccountabilityChallenge {
  const AccountabilityChallenge({
    required this.id,
    required this.groupId,
    required this.title,
    required this.description,
    required this.metric,
    required this.target,
    required this.startDate,
    required this.endDate,
  });

  final String id;
  final String groupId;
  final String title;
  final String description;
  final ChallengeMetric metric;
  final int target;
  final DateTime startDate;
  final DateTime endDate;
}

@immutable
final class AccountabilityChallengeProgress {
  const AccountabilityChallengeProgress({
    required this.challenge,
    required this.current,
  });

  final AccountabilityChallenge challenge;
  final int current;
  int get remaining => (challenge.target - current).clamp(0, challenge.target);
  bool get completed => current >= challenge.target;
  double get progress =>
      challenge.target == 0 ? 1 : (current / challenge.target).clamp(0, 1);
}
