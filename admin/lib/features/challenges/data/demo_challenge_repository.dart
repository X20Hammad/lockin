// Deterministic in-memory challenge repository.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/challenge_repository.dart';
import '../domain/demo_challenge.dart';

final challengeRepositoryProvider = Provider<ChallengeRepository>(
  (ref) => DemoChallengeRepository(),
);

final class DemoChallengeRepository implements ChallengeRepository {
  DemoChallengeRepository();

  var _nextDuplicateId = 1004;

  final List<DemoChallenge> _items = [
    DemoChallenge(
      id: 'CH-1001',
      name: 'Three Task Tuesday',
      description:
          'A fictional daily challenge focused on completing three tasks.',
      category: DemoChallengeCategory.tasks,
      difficulty: DemoChallengeDifficulty.easy,
      type: DemoChallengeType.daily,
      durationDays: 1,
      xpReward: 30,
      startAt: DateTime.utc(2026, 12, 17),
      endAt: DateTime.utc(2026, 12, 17, 23, 59),
      status: DemoChallengeStatus.active,
      participantCount: 284,
    ),
    DemoChallenge(
      id: 'CH-1002',
      name: 'Seven Day Focus',
      description: 'A fictional weekly focus consistency challenge.',
      category: DemoChallengeCategory.focus,
      difficulty: DemoChallengeDifficulty.medium,
      type: DemoChallengeType.weekly,
      durationDays: 7,
      xpReward: 120,
      startAt: DateTime.utc(2026, 12, 15),
      endAt: DateTime.utc(2026, 12, 21),
      status: DemoChallengeStatus.active,
      participantCount: 146,
    ),
    DemoChallenge(
      id: 'CH-1003',
      name: 'Habit Momentum Sprint',
      description: 'A fictional 21-day custom habit challenge.',
      category: DemoChallengeCategory.habits,
      difficulty: DemoChallengeDifficulty.hard,
      type: DemoChallengeType.custom,
      durationDays: 21,
      xpReward: 300,
      startAt: DateTime.utc(2027, 1, 5),
      endAt: DateTime.utc(2027, 1, 25),
      status: DemoChallengeStatus.upcoming,
      participantCount: 92,
    ),
  ];

  @override
  Future<List<DemoChallenge>> load() async => List.unmodifiable(_items);

  @override
  Future<List<DemoChallenge>> search({
    required String query,
    DemoChallengeCategory? category,
    DemoChallengeStatus? status,
    required DemoChallengeSort sort,
  }) async {
    var result = List<DemoChallenge>.of(_items);
    final needle = query.trim().toLowerCase();
    if (needle.isNotEmpty) {
      result = result
          .where(
            (item) =>
                item.name.toLowerCase().contains(needle) ||
                item.description.toLowerCase().contains(needle),
          )
          .toList();
    }
    if (category != null) {
      result = result.where((item) => item.category == category).toList();
    }
    if (status != null) {
      result = result.where((item) => item.status == status).toList();
    }
    result.sort(switch (sort) {
      DemoChallengeSort.newest => (a, b) => b.startAt.compareTo(a.startAt),
      DemoChallengeSort.title => (a, b) => a.name.toLowerCase().compareTo(
        b.name.toLowerCase(),
      ),
      DemoChallengeSort.xp => (a, b) => b.xpReward.compareTo(a.xpReward),
    });
    return List.unmodifiable(result);
  }

  @override
  Future<DemoChallenge> create(DemoChallenge challenge) async {
    _validate(challenge);
    if (_items.any((item) => item.id == challenge.id)) {
      throw ArgumentError('Demo challenge ID already exists.');
    }
    _items.insert(0, challenge);
    return challenge;
  }

  @override
  Future<DemoChallenge> update(DemoChallenge challenge) async {
    _validate(challenge);
    final index = _items.indexWhere((item) => item.id == challenge.id);
    if (index < 0) throw ArgumentError('Demo challenge not found.');
    _items[index] = challenge;
    return challenge;
  }

  @override
  Future<DemoChallenge> duplicate(String id) async {
    final original = await get(id);
    if (original == null) throw ArgumentError('Demo challenge not found.');
    final duplicated = original.copyWith(
      name: '${original.name} Copy',
      status: DemoChallengeStatus.draft,
    );
    var generatedId = 'CH-${_nextDuplicateId++}';
    while (_items.any((item) => item.id == generatedId)) {
      generatedId = 'CH-${_nextDuplicateId++}';
    }
    final generated = _copyWithId(duplicated, generatedId);
    _items.insert(0, generated);
    return generated;
  }

  DemoChallenge _copyWithId(DemoChallenge challenge, String id) =>
      DemoChallenge(
        id: id,
        name: challenge.name,
        description: challenge.description,
        category: challenge.category,
        difficulty: challenge.difficulty,
        type: challenge.type,
        durationDays: challenge.durationDays,
        xpReward: challenge.xpReward,
        startAt: challenge.startAt,
        endAt: challenge.endAt,
        status: challenge.status,
        participantCount: 0,
      );

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((item) => item.id == id);
  }

  @override
  Future<DemoChallenge?> get(String id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  void _validate(DemoChallenge challenge) {
    if (challenge.name.trim().isEmpty) {
      throw ArgumentError('Challenge name is required.');
    }
    if (challenge.description.trim().isEmpty) {
      throw ArgumentError('Challenge description is required.');
    }
    if (challenge.durationDays < 1) {
      throw ArgumentError('Duration must be at least one day.');
    }
    if (challenge.xpReward < 1) {
      throw ArgumentError('XP reward must be at least 1.');
    }
    if (challenge.endAt.isBefore(challenge.startAt)) {
      throw ArgumentError('End date must not precede start date.');
    }
    final startDate = DateTime.utc(
      challenge.startAt.year,
      challenge.startAt.month,
      challenge.startAt.day,
    );
    final endDate = DateTime.utc(
      challenge.endAt.year,
      challenge.endAt.month,
      challenge.endAt.day,
    );
    final inclusiveDays = endDate.difference(startDate).inDays + 1;
    if (inclusiveDays != challenge.durationDays) {
      throw ArgumentError('Duration must match the selected date range.');
    }
  }
}
