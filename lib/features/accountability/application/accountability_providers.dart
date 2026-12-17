// Riverpod providers for local accountability groups and challenges.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/drift_accountability_repository.dart';
import '../domain/accountability_models.dart';

final accountabilityGroupsProvider = StreamProvider<List<AccountabilityGroup>>(
  (ref) => ref.watch(accountabilityRepositoryProvider).watchGroups(),
);

final accountabilityChallengesProvider =
    StreamProvider<List<AccountabilityChallengeProgress>>(
      (ref) =>
          ref.watch(accountabilityRepositoryProvider).watchChallengeProgress(),
    );
