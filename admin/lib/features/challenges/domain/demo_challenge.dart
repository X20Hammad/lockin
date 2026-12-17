// Fictional admin challenge models.

import 'package:flutter/foundation.dart';

enum DemoChallengeType { daily, weekly, custom }

enum DemoChallengeCategory { tasks, habits, focus, study, accountability }

enum DemoChallengeDifficulty { easy, medium, hard }

enum DemoChallengeStatus { draft, upcoming, active, completed, archived }

enum DemoChallengeSort { newest, title, xp }

@immutable
final class DemoChallenge {
  const DemoChallenge({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.type,
    required this.durationDays,
    required this.xpReward,
    required this.startAt,
    required this.endAt,
    required this.status,
    required this.participantCount,
  });

  final String id;
  final String name;
  final String description;
  final DemoChallengeCategory category;
  final DemoChallengeDifficulty difficulty;
  final DemoChallengeType type;
  final int durationDays;
  final int xpReward;
  final DateTime startAt;
  final DateTime endAt;
  final DemoChallengeStatus status;
  final int participantCount;

  DemoChallenge copyWith({
    String? name,
    String? description,
    DemoChallengeCategory? category,
    DemoChallengeDifficulty? difficulty,
    DemoChallengeType? type,
    int? durationDays,
    int? xpReward,
    DateTime? startAt,
    DateTime? endAt,
    DemoChallengeStatus? status,
    int? participantCount,
  }) => DemoChallenge(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    category: category ?? this.category,
    difficulty: difficulty ?? this.difficulty,
    type: type ?? this.type,
    durationDays: durationDays ?? this.durationDays,
    xpReward: xpReward ?? this.xpReward,
    startAt: startAt ?? this.startAt,
    endAt: endAt ?? this.endAt,
    status: status ?? this.status,
    participantCount: participantCount ?? this.participantCount,
  );
}
