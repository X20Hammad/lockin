// Configurable XP, level, achievement, and challenge rules.

import 'package:flutter/foundation.dart';

abstract final class GamificationRules {
  static const taskCompletionXp = 15;
  static const habitCompletionXp = 10;
  static const focusCompletionXp = 25;
  static const dailyChallengeXp = 30;
  static const weeklyChallengeXp = 50;

  static int levelForXp(int xp) {
    var level = 1;
    var totalRequired = 0;
    while (totalRequired + xpForLevel(level) <= xp) {
      totalRequired += xpForLevel(level);
      level++;
    }
    return level;
  }

  static int xpForLevel(int level) => 100 * level;

  static int xpIntoLevel(int xp) {
    var level = 1;
    var consumed = 0;
    while (consumed + xpForLevel(level) <= xp) {
      consumed += xpForLevel(level);
      level++;
    }
    return xp - consumed;
  }
}

@immutable
final class GamificationLevel {
  const GamificationLevel({
    required this.level,
    required this.totalXp,
    required this.xpIntoLevel,
    required this.xpRequired,
  });

  final int level;
  final int totalXp;
  final int xpIntoLevel;
  final int xpRequired;
  double get progress => xpRequired == 0 ? 1 : xpIntoLevel / xpRequired;
}

final class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
  });

  final String id;
  final String title;
  final String description;
}

final class ChallengeDefinition {
  const ChallengeDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.period,
  });

  final String id;
  final String title;
  final String description;
  final int target;
  final String period;
}

abstract final class GamificationDefinitions {
  static const achievements = <AchievementDefinition>[
    AchievementDefinition(
      id: 'first_task',
      title: 'First Finish',
      description: 'Complete your first task.',
    ),
    AchievementDefinition(
      id: 'first_habit',
      title: 'Habit Ignited',
      description: 'Complete your first habit repetition.',
    ),
    AchievementDefinition(
      id: 'first_focus',
      title: 'Locked In',
      description: 'Complete your first Focus session.',
    ),
    AchievementDefinition(
      id: 'task_10',
      title: 'Task Momentum',
      description: 'Complete 10 tasks.',
    ),
    AchievementDefinition(
      id: 'task_50',
      title: 'Task Commander',
      description: 'Complete 50 tasks.',
    ),
    AchievementDefinition(
      id: 'focus_300',
      title: 'Five-Hour Focus',
      description: 'Complete 300 minutes of Focus time.',
    ),
    AchievementDefinition(
      id: 'daily_activity_7',
      title: 'Weekly Consistency',
      description: 'Record productive activity on 7 distinct days.',
    ),
    AchievementDefinition(
      id: 'habit_streak_7',
      title: 'Seven-Day Streak',
      description: 'Maintain a 7-day completion streak for a habit.',
    ),
  ];

  static const challenges = <ChallengeDefinition>[
    ChallengeDefinition(
      id: 'daily_three_tasks',
      title: 'Finish Three Tasks',
      description: 'Complete three tasks today.',
      target: 3,
      period: 'Daily',
    ),
    ChallengeDefinition(
      id: 'daily_habit_streak',
      title: 'Protect the Streak',
      description: 'Complete a habit for three consecutive days.',
      target: 3,
      period: 'Daily',
    ),
    ChallengeDefinition(
      id: 'weekly_two_focus',
      title: 'Two Deep Sessions',
      description: 'Complete two Focus sessions this week.',
      target: 2,
      period: 'Weekly',
    ),
  ];
}
