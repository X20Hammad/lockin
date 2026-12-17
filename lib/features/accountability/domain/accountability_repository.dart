// Repository boundary for local and future cloud accountability features.

import 'accountability_models.dart';

abstract interface class AccountabilityRepository {
  Stream<List<AccountabilityGroup>> watchGroups();
  Stream<List<AccountabilityMember>> watchMembers(String groupId);
  Future<void> createGroup({required String name, required String description});
  Future<void> updateGroup(
    AccountabilityGroup group, {
    required String name,
    required String description,
  });
  Future<void> deleteGroup(String groupId);
  Future<void> addMember(String groupId, String displayName);
  Future<void> removeMember(String memberId);

  Stream<List<AccountabilityChallenge>> watchChallenges();
  Stream<List<AccountabilityChallengeProgress>> watchChallengeProgress();
  Future<void> createChallenge({
    required String groupId,
    required String title,
    required String description,
    required ChallengeMetric metric,
    required int target,
    required DateTime startDate,
    required DateTime endDate,
  });
  Future<void> deleteChallenge(String challengeId);
}
