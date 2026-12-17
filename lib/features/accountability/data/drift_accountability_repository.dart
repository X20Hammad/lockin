// Drift implementation of locally managed accountability groups and challenges.

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/clock.dart';
import '../../../core/domain/enums.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/database_providers.dart';
import '../domain/accountability_models.dart';
import '../domain/accountability_repository.dart';

final accountabilityRepositoryProvider = Provider<AccountabilityRepository>((
  ref,
) {
  return DriftAccountabilityRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  );
});

final class DriftAccountabilityRepository implements AccountabilityRepository {
  DriftAccountabilityRepository(this.database, this.clock);

  final AppDatabase database;
  final Clock clock;
  static const Uuid _uuid = Uuid();

  @override
  Stream<List<AccountabilityGroup>> watchGroups() {
    final query = database.select(database.accountabilityGroups)
      ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => AccountabilityGroup(
              id: row.id,
              name: row.name,
              description: row.description,
              createdAt: row.createdAt.toUtc(),
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Stream<List<AccountabilityMember>> watchMembers(String groupId) {
    final query = database.select(database.accountabilityMembers)
      ..where((row) => row.groupId.equals(groupId));
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => AccountabilityMember(
              id: row.id,
              groupId: row.groupId,
              displayName: row.displayName,
              role: row.role,
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Future<void> createGroup({
    required String name,
    required String description,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError('Enter a group name.');
    }
    await database
        .into(database.accountabilityGroups)
        .insert(
          AccountabilityGroupsCompanion.insert(
            id: _uuid.v4(),
            name: cleanName,
            description: Value(
              description.trim().isEmpty ? null : description.trim(),
            ),
            createdAt: clock.now().toUtc(),
          ),
        );
  }

  @override
  Future<void> updateGroup(
    AccountabilityGroup group, {
    required String name,
    required String description,
  }) async {
    await (database.update(
      database.accountabilityGroups,
    )..where((row) => row.id.equals(group.id))).write(
      AccountabilityGroupsCompanion(
        name: Value(name.trim()),
        description: Value(
          description.trim().isEmpty ? null : description.trim(),
        ),
      ),
    );
  }

  @override
  Future<void> deleteGroup(String groupId) async {
    await (database.delete(
      database.accountabilityGroups,
    )..where((row) => row.id.equals(groupId))).go();
  }

  @override
  Future<void> addMember(String groupId, String displayName) async {
    final clean = displayName.trim();
    if (clean.isEmpty) throw ArgumentError('Enter a member name.');
    final existing = await (database.select(
      database.accountabilityMembers,
    )..where((row) => row.groupId.equals(groupId))).get();
    if (existing.any(
      (row) => row.displayName.toLowerCase() == clean.toLowerCase(),
    )) {
      throw ArgumentError('This member label already exists.');
    }
    await database
        .into(database.accountabilityMembers)
        .insert(
          AccountabilityMembersCompanion.insert(
            id: _uuid.v4(),
            groupId: groupId,
            displayName: clean,
            role: const Value('member'),
            createdAt: clock.now().toUtc(),
          ),
        );
  }

  @override
  Future<void> removeMember(String memberId) async {
    await (database.delete(
      database.accountabilityMembers,
    )..where((row) => row.id.equals(memberId))).go();
  }

  @override
  Stream<List<AccountabilityChallenge>> watchChallenges() {
    final query = database.select(database.accountabilityChallenges)
      ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]);
    return query.watch().map(
      (rows) => rows.map(_challengeFromRow).toList(growable: false),
    );
  }

  AccountabilityChallenge _challengeFromRow(AccountabilityChallengeRow row) {
    final metric = switch (row.metric) {
      'tasks' => ChallengeMetric.tasks,
      'habit_days' => ChallengeMetric.habitDays,
      'focus_minutes' => ChallengeMetric.focusMinutes,
      _ => ChallengeMetric.tasks,
    };
    return AccountabilityChallenge(
      id: row.id,
      groupId: row.groupId,
      title: row.title,
      description: row.description ?? '',
      metric: metric,
      target: row.target,
      startDate: DateTime.parse('${row.startDate}T00:00:00Z'),
      endDate: DateTime.parse('${row.endDate}T23:59:59Z'),
    );
  }

  @override
  Stream<List<AccountabilityChallengeProgress>>
  watchChallengeProgress() async* {
    await for (final challenges in watchChallenges()) {
      final output = <AccountabilityChallengeProgress>[];
      for (final challenge in challenges) {
        output.add(
          AccountabilityChallengeProgress(
            challenge: challenge,
            current: await _currentProgress(challenge),
          ),
        );
      }
      yield output;
    }
  }

  Future<int> _currentProgress(AccountabilityChallenge challenge) async {
    final lower = challenge.startDate;
    final upper = challenge.endDate;
    switch (challenge.metric) {
      case ChallengeMetric.tasks:
        final completions = await database.select(database.completions).get();
        final taskIds = (await database.select(database.commitments).get())
            .where((row) => row.type == CommitmentType.task)
            .map((row) => row.id)
            .toSet();
        return completions.where((row) {
          final date = DateTime.parse('${row.date}T00:00:00Z');
          return row.status == CompletionStatus.done &&
              taskIds.contains(row.commitmentId) &&
              !date.isBefore(lower) &&
              !date.isAfter(upper);
        }).length;
      case ChallengeMetric.habitDays:
        final completions = await database.select(database.completions).get();
        final habits = (await database.select(database.commitments).get())
            .where((row) => row.type == CommitmentType.habit)
            .toList(growable: false);
        final targetById = {
          for (final habit in habits) habit.id: habit.targetCount,
        };
        return completions.where((row) {
          final date = DateTime.parse('${row.date}T00:00:00Z');
          return targetById.containsKey(row.commitmentId) &&
              row.count >= (targetById[row.commitmentId] ?? 1) &&
              !date.isBefore(lower) &&
              !date.isAfter(upper);
        }).length;
      case ChallengeMetric.focusMinutes:
        final sessions = await database.select(database.focusSessions).get();
        return sessions
            .where(
              (row) =>
                  row.status == 'completed' &&
                  row.completedAt != null &&
                  !row.completedAt!.isBefore(lower) &&
                  !row.completedAt!.isAfter(upper),
            )
            .fold<int>(0, (sum, row) => sum + row.elapsedSeconds ~/ 60);
    }
  }

  @override
  Future<void> createChallenge({
    required String groupId,
    required String title,
    required String description,
    required ChallengeMetric metric,
    required int target,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (title.trim().isEmpty) throw ArgumentError('Enter a challenge title.');
    if (target < 1) throw ArgumentError('Challenge target must be at least 1.');
    if (endDate.isBefore(startDate)) {
      throw ArgumentError('Challenge end date must follow the start date.');
    }
    final metricName = switch (metric) {
      ChallengeMetric.tasks => 'tasks',
      ChallengeMetric.habitDays => 'habit_days',
      ChallengeMetric.focusMinutes => 'focus_minutes',
    };
    await database
        .into(database.accountabilityChallenges)
        .insert(
          AccountabilityChallengesCompanion.insert(
            id: _uuid.v4(),
            groupId: groupId,
            title: title.trim(),
            description: Value(
              description.trim().isEmpty ? null : description.trim(),
            ),
            metric: metricName,
            target: target,
            startDate:
                '${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
            endDate:
                '${endDate.year.toString().padLeft(4, '0')}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}',
            createdAt: clock.now().toUtc(),
          ),
        );
  }

  @override
  Future<void> deleteChallenge(String challengeId) async {
    await (database.delete(
      database.accountabilityChallenges,
    )..where((row) => row.id.equals(challengeId))).go();
  }
}
