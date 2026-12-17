// Replaceable demo challenge repository contract.

import 'demo_challenge.dart';

abstract interface class ChallengeRepository {
  Future<List<DemoChallenge>> load();
  Future<List<DemoChallenge>> search({
    required String query,
    DemoChallengeCategory? category,
    DemoChallengeStatus? status,
    required DemoChallengeSort sort,
  });
  Future<DemoChallenge> create(DemoChallenge challenge);
  Future<DemoChallenge> update(DemoChallenge challenge);
  Future<DemoChallenge> duplicate(String id);
  Future<void> delete(String id);
  Future<DemoChallenge?> get(String id);
}
