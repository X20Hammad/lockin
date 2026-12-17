// Local-first XP, achievement, and challenge reconciliation service.

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/calendar_date.dart';
import '../../../core/domain/clock.dart';
import '../../../core/domain/enums.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/database_providers.dart';
import '../../focus/domain/focus_session.dart';
import '../domain/gamification_rules.dart';
import '../domain/gamification_snapshot.dart';

final gamificationServiceProvider = Provider<GamificationService>((ref) {
  return GamificationService(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  );
});

final gamificationSnapshotProvider = FutureProvider<GamificationSnapshot>((
  ref,
) async {
  final service = ref.watch(gamificationServiceProvider);
  await service.reconcile();
  return service.snapshot();
});

final class GamificationService {
  GamificationService(this.database, this.clock);

  final AppDatabase database;
  final Clock clock;
  static const Uuid _uuid = Uuid();

  Future<void> awardTask(String taskId) => _award(
    sourceType: 'task',
    sourceId: taskId,
    xp: GamificationRules.taskCompletionXp,
  );

  Future<void> removeTaskReward(String taskId) =>
      _remove(sourceType: 'task', sourceId: taskId);

  Future<void> awardHabit(String habitId, CalendarDate date) => _award(
    sourceType: 'habit',
    sourceId: '$habitId:${date.format()}',
    xp: GamificationRules.habitCompletionXp,
  );

  Future<void> removeHabitReward(String habitId, CalendarDate date) =>
      _remove(sourceType: 'habit', sourceId: '$habitId:${date.format()}');

  Future<void> awardFocus(String sessionId) => _award(
    sourceType: 'focus',
    sourceId: sessionId,
    xp: GamificationRules.focusCompletionXp,
  );

  Future<void> removeFocusReward(String sessionId) =>
      _remove(sourceType: 'focus', sourceId: sessionId);

  Future<void> reconcile() async {
    await database.transaction(() async {
      await _reconcileTaskAndHabitCompletionRewards();
      await _reconcileFocusRewards();
      await _reconcileAchievements();
      await _reconcileChallenges();
    });
  }

  Future<void> _reconcileTaskAndHabitCompletionRewards() async {
    final completions = await database.select(database.completions).get();
    final commitments = await database.select(database.commitments).get();
    final activeIds = <String, CommitmentRow>{};
    for (final commitment in commitments) {
      activeIds[commitment.id] = commitment;
    }

    for (final completion in completions) {
      final commitment = activeIds[completion.commitmentId];
      if (commitment == null) continue;
      if (commitment.type == CommitmentType.task.name &&
          completion.status == CompletionStatus.done.name) {
        await _awardIfMissing(
          sourceType: 'task',
          sourceId: completion.commitmentId,
          xp: GamificationRules.taskCompletionXp,
        );
      }
      if (commitment.type == CommitmentType.habit.name &&
          completion.status == CompletionStatus.done.name &&
          completion.count >= commitment.targetCount) {
        await _awardIfMissing(
          sourceType: 'habit',
          sourceId: '${completion.commitmentId}:${completion.date}',
          xp: GamificationRules.habitCompletionXp,
        );
      }
    }

    await _removeRewardsNotRepresentedByCompletions();
  }

  Future<void> _removeRewardsNotRepresentedByCompletions() async {
    final events = await database.select(database.xpEvents).get();
    final completions = await database.select(database.completions).get();
    final completionsByKey = <String>{
      for (final completion in completions)
        '${completion.commitmentId}:${completion.date}',
    };
    for (final event in events) {
      if (event.sourceType == 'habit') {
        final parts = event.sourceId.split(':');
        if (parts.length < 2 ||
            !completionsByKey.contains('${parts.first}:${parts.last}')) {
          await (database.delete(
            database.xpEvents,
          )..where((row) => row.id.equals(event.id))).go();
        }
      }
      if (event.sourceType == 'task') {
        final exists = completions.any(
          (completion) =>
              completion.commitmentId == event.sourceId &&
              completion.status == CompletionStatus.done.name,
        );
        if (!exists) {
          await (database.delete(
            database.xpEvents,
          )..where((row) => row.id.equals(event.id))).go();
        }
      }
    }
  }

  Future<void> _reconcileFocusRewards() async {
    final sessions = await database.select(database.focusSessions).get();
    for (final session in sessions) {
      if (session.status == FocusSessionStatus.completed.name) {
        await _awardIfMissing(
          sourceType: 'focus',
          sourceId: session.id,
          xp: GamificationRules.focusCompletionXp,
        );
      }
    }
    final events = await (database.select(
      database.xpEvents,
    )..where((row) => row.sourceType.equals('focus'))).get();
    for (final event in events) {
      final exists = sessions.any(
        (session) =>
            session.id == event.sourceId &&
            session.status == FocusSessionStatus.completed.name,
      );
      if (!exists) {
        await (database.delete(
          database.xpEvents,
        )..where((row) => row.id.equals(event.id))).go();
      }
    }
  }

  Future<void> _reconcileAchievements() async {
    final completions = await database.select(database.completions).get();
    final commitments = await database.select(database.commitments).get();
    final sessions = await database.select(database.focusSessions).get();
    final taskIds = commitments
        .where((row) => row.type == CommitmentType.task.name)
        .map((row) => row.id)
        .toSet();
    final habitIds = commitments
        .where((row) => row.type == CommitmentType.habit.name)
        .map((row) => row.id)
        .toSet();
    final taskCompletions = completions
        .where(
          (row) =>
              taskIds.contains(row.commitmentId) &&
              row.status == CompletionStatus.done.name,
        )
        .length;
    final habitCompletions = completions
        .where(
          (row) =>
              habitIds.contains(row.commitmentId) &&
              row.status == CompletionStatus.done.name,
        )
        .length;
    final completedSessions = sessions
        .where((row) => row.status == FocusSessionStatus.completed.name)
        .toList();
    final focusMinutes = completedSessions.fold<int>(
      0,
      (sum, row) => sum + row.elapsedSeconds ~/ 60,
    );
    final activityDays = completions
        .where((row) => row.status == CompletionStatus.done.name)
        .map((row) => row.date)
        .toSet();

    final conditions = <String, bool>{
      'first_task': taskCompletions >= 1,
      'first_habit': habitCompletions >= 1,
      'first_focus': completedSessions.isNotEmpty,
      'task_10': taskCompletions >= 10,
      'task_50': taskCompletions >= 50,
      'focus_300': focusMinutes >= 300,
      'daily_activity_7': activityDays.length >= 7,
      'habit_streak_7': await _habitStreakAtLeast(7),
    };
    for (final entry in conditions.entries) {
      if (!entry.value) continue;
      final existing = await (database.select(
        database.achievements,
      )..where((row) => row.achievementId.equals(entry.key))).getSingleOrNull();
      if (existing == null) {
        await database
            .into(database.achievements)
            .insert(
              AchievementsCompanion.insert(
                achievementId: entry.key,
                unlockedAt: clock.now().toUtc(),
              ),
            );
      }
    }
  }

  Future<bool> _habitStreakAtLeast(int target) async {
    final commitments = await database.select(database.commitments).get();
    final completions = await database.select(database.completions).get();
    final habitIds = commitments
        .where((row) => row.type == CommitmentType.habit.name)
        .map((row) => row.id)
        .toSet();
    for (final habitId in habitIds) {
      final dates = completions
          .where(
            (row) =>
                row.commitmentId == habitId &&
                row.status == CompletionStatus.done.name &&
                row.count >=
                    (commitments
                            .where((row) => row.id == habitId)
                            .singleOrNull
                            ?.targetCount ??
                        1),
          )
          .map((row) => row.date)
          .toSet();
      var streak = 0;
      var date = CalendarDate.today(clock);
      while (dates.contains(date.format())) {
        streak++;
        date = date.addDays(-1);
      }
      if (streak >= target) return true;
    }
    return false;
  }

  Future<void> _reconcileChallenges() async {
    final now = clock.now().toUtc();
    final today = CalendarDate.today(clock);
    final completions = await database.select(database.completions).get();
    final commitments = await database.select(database.commitments).get();
    final taskIds = commitments
        .where((row) => row.type == CommitmentType.task.name)
        .map((row) => row.id)
        .toSet();
    final habitIds = commitments
        .where((row) => row.type == CommitmentType.habit.name)
        .map((row) => row.id)
        .toSet();

    final dailyTasks = completions
        .where(
          (row) =>
              row.date == today.format() && taskIds.contains(row.commitmentId),
        )
        .length;
    await _completeChallenge(
      'daily_three_tasks',
      today.format(),
      dailyTasks >= 3,
      GamificationRules.dailyChallengeXp,
    );

    final streakChallenge = await _habitStreakAtLeast(3);
    await _completeChallenge(
      'daily_habit_streak',
      today.format(),
      streakChallenge,
      GamificationRules.dailyChallengeXp,
    );

    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final period = '${weekStart.year}-${weekStart.month}-${weekStart.day}';
    final sessions = await database.select(database.focusSessions).get();
    final focusCount = sessions.where((session) {
      if (session.status != FocusSessionStatus.completed.name ||
          session.completedAt == null) {
        return false;
      }
      final completed = session.completedAt!.toUtc();
      return !completed.isBefore(
        DateTime.utc(weekStart.year, weekStart.month, weekStart.day),
      );
    }).length;
    await _completeChallenge(
      'weekly_two_focus',
      period,
      focusCount >= 2,
      GamificationRules.weeklyChallengeXp,
    );
  }

  Future<void> _completeChallenge(
    String challengeId,
    String periodKey,
    bool complete,
    int rewardXp,
  ) async {
    if (!complete) return;
    final existing =
        await (database.select(database.challengeCompletions)..where(
              (row) =>
                  row.challengeId.equals(challengeId) &
                  row.periodKey.equals(periodKey),
            ))
            .getSingleOrNull();
    if (existing != null) return;
    await database
        .into(database.challengeCompletions)
        .insert(
          ChallengeCompletionsCompanion.insert(
            id: _uuid.v4(),
            challengeId: challengeId,
            periodKey: periodKey,
            completedAt: clock.now().toUtc(),
          ),
        );
    await _awardIfMissing(
      sourceType: 'challenge',
      sourceId: '$challengeId:$periodKey',
      xp: rewardXp,
    );
  }

  Future<int> totalXp() async {
    final events = await database.select(database.xpEvents).get();
    return events.fold<int>(0, (sum, event) => sum + event.xp);
  }

  Future<GamificationSnapshot> snapshot() async {
    final xp = await totalXp();
    final levelNumber = GamificationRules.levelForXp(xp);
    final level = GamificationLevel(
      level: levelNumber,
      totalXp: xp,
      xpIntoLevel: GamificationRules.xpIntoLevel(xp),
      xpRequired: GamificationRules.xpForLevel(levelNumber),
    );

    final unlocked = await database.select(database.achievements).get();
    final unlockedById = <String, DateTime>{
      for (final row in unlocked) row.achievementId: row.unlockedAt,
    };
    final achievementStates = GamificationDefinitions.achievements
        .map(
          (definition) => AchievementState(
            definition: definition,
            unlockedAt: unlockedById[definition.id],
          ),
        )
        .toList(growable: false);

    final now = clock.now().toUtc();
    final today = CalendarDate.today(clock);
    final completions = await database.select(database.completions).get();
    final commitments = await database.select(database.commitments).get();
    final taskIds = commitments
        .where((row) => row.type == CommitmentType.task.name)
        .map((row) => row.id)
        .toSet();
    final dailyTasks = completions
        .where(
          (row) =>
              row.date == today.format() && taskIds.contains(row.commitmentId),
        )
        .length;
    final streak = await _habitStreakAtLeast(3) ? 3 : 0;
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final sessions = await database.select(database.focusSessions).get();
    final focusCount = sessions.where((session) {
      if (session.status != FocusSessionStatus.completed.name ||
          session.completedAt == null)
        return false;
      final completed = session.completedAt!.toUtc();
      return !completed.isBefore(
        DateTime.utc(weekStart.year, weekStart.month, weekStart.day),
      );
    }).length;
    final challengeProgress = <ChallengeProgress>[
      ChallengeProgress(
        definition: GamificationDefinitions.challenges[0],
        current: dailyTasks,
        completed: dailyTasks >= 3,
      ),
      ChallengeProgress(
        definition: GamificationDefinitions.challenges[1],
        current: streak,
        completed: streak >= 3,
      ),
      ChallengeProgress(
        definition: GamificationDefinitions.challenges[2],
        current: focusCount,
        completed: focusCount >= 2,
      ),
    ];

    return GamificationSnapshot(
      level: level,
      achievements: achievementStates,
      challenges: challengeProgress,
    );
  }

  Future<void> _award({
    required String sourceType,
    required String sourceId,
    required int xp,
  }) async {
    await _awardIfMissing(sourceType: sourceType, sourceId: sourceId, xp: xp);
    await reconcile();
  }

  Future<void> _awardIfMissing({
    required String sourceType,
    required String sourceId,
    required int xp,
  }) async {
    final existing =
        await (database.select(database.xpEvents)..where(
              (row) =>
                  row.sourceType.equals(sourceType) &
                  row.sourceId.equals(sourceId),
            ))
            .getSingleOrNull();
    if (existing != null) return;
    await database
        .into(database.xpEvents)
        .insert(
          XpEventsCompanion.insert(
            id: _uuid.v4(),
            sourceType: sourceType,
            sourceId: sourceId,
            xp: xp,
            awardedAt: clock.now().toUtc(),
          ),
        );
  }

  Future<void> _remove({
    required String sourceType,
    required String sourceId,
  }) async {
    await database.transaction(() async {
      await (database.delete(database.xpEvents)..where(
            (row) =>
                row.sourceType.equals(sourceType) &
                row.sourceId.equals(sourceId),
          ))
          .go();
      await reconcile();
    });
  }
}
