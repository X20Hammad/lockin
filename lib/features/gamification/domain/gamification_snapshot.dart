// Read models for gamification UI.

import 'gamification_rules.dart';

final class AchievementState {
  const AchievementState({required this.definition, required this.unlockedAt});

  final AchievementDefinition definition;
  final DateTime? unlockedAt;
  bool get isUnlocked => unlockedAt != null;
}

final class ChallengeProgress {
  const ChallengeProgress({
    required this.definition,
    required this.current,
    required this.completed,
  });

  final ChallengeDefinition definition;
  final int current;
  final bool completed;
  double get progress =>
      definition.target == 0 ? 1 : (current / definition.target).clamp(0, 1);
}

final class GamificationSnapshot {
  const GamificationSnapshot({
    required this.level,
    required this.achievements,
    required this.challenges,
  });

  final GamificationLevel level;
  final List<AchievementState> achievements;
  final List<ChallengeProgress> challenges;
}
