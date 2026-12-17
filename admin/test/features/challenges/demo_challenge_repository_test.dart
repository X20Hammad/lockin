// Tests for demo challenge CRUD, filtering, duplication, and validation.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lockin_admin/features/challenges/application/challenge_providers.dart';
import 'package:lockin_admin/features/challenges/data/demo_challenge_repository.dart';
import 'package:lockin_admin/features/challenges/domain/demo_challenge.dart';

DemoChallenge _withId(
  DemoChallenge value,
  String id, {
  int? durationDays,
  int? xpReward,
  DateTime? endAt,
}) => DemoChallenge(
  id: id,
  name: value.name,
  description: value.description,
  category: value.category,
  difficulty: value.difficulty,
  type: value.type,
  durationDays: durationDays ?? value.durationDays,
  xpReward: xpReward ?? value.xpReward,
  startAt: value.startAt,
  endAt: endAt ?? value.endAt,
  status: value.status,
  participantCount: value.participantCount,
);

void main() {
  test('challenge CRUD and duplication work in one session', () async {
    final repository = DemoChallengeRepository();
    final original = (await repository.load()).first;
    final duplicated = await repository.duplicate(original.id);
    final secondDuplicate = await repository.duplicate(original.id);
    expect(duplicated.name, contains('Copy'));
    expect(duplicated.status, DemoChallengeStatus.draft);
    expect(secondDuplicate.id, isNot(duplicated.id));
    await repository.delete(duplicated.id);
    expect(await repository.get(duplicated.id), isNull);
  });

  test('challenge search and sorting work', () async {
    final repository = DemoChallengeRepository();
    final results = await repository.search(
      query: 'focus',
      category: DemoChallengeCategory.focus,
      sort: DemoChallengeSort.xp,
    );
    expect(results, isNotEmpty);
  });

  test(
    'challenge validation rejects invalid dates, duration, and XP',
    () async {
      final repository = DemoChallengeRepository();
      final valid = (await repository.load()).first;
      await expectLater(
        repository.create(_withId(valid, 'CH-BAD-DURATION', durationDays: 0)),
        throwsArgumentError,
      );
      await expectLater(
        repository.create(_withId(valid, 'CH-BAD-XP', xpReward: 0)),
        throwsArgumentError,
      );
      await expectLater(
        repository.create(
          _withId(valid, 'CH-BAD-DATES', endAt: DateTime.utc(2026, 12, 10)),
        ),
        throwsArgumentError,
      );
      await expectLater(repository.create(valid), throwsArgumentError);
    },
  );

  test('challenge duration must match its inclusive date range', () async {
    final repository = DemoChallengeRepository();
    final challenge = (await repository.load()).first.copyWith(durationDays: 2);
    await expectLater(repository.create(challenge), throwsArgumentError);
  });

  test('challenge status updates work', () async {
    final repository = DemoChallengeRepository();
    final original = (await repository.load()).first;
    final updated = await repository.update(
      original.copyWith(status: DemoChallengeStatus.completed),
    );
    expect(updated.status, DemoChallengeStatus.completed);
  });

  test(
    'challenge provider applies query state to repository results',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container
          .read(challengeQueryProvider.notifier)
          .setQuery('Seven Day Focus');
      final results = await container.read(demoChallengesProvider.future);
      expect(results, hasLength(1));
      expect(results.single.id, 'CH-1002');
    },
  );
}
