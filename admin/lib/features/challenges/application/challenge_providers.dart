// Riverpod providers for demo challenge management.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_challenge_repository.dart';
import '../domain/demo_challenge.dart';

final class ChallengeQuery {
  const ChallengeQuery({
    this.query = '',
    this.category,
    this.status,
    this.sort = DemoChallengeSort.newest,
  });

  final String query;
  final DemoChallengeCategory? category;
  final DemoChallengeStatus? status;
  final DemoChallengeSort sort;

  ChallengeQuery copyWith({
    String? query,
    DemoChallengeCategory? category,
    bool clearCategory = false,
    DemoChallengeStatus? status,
    bool clearStatus = false,
    DemoChallengeSort? sort,
  }) => ChallengeQuery(
    query: query ?? this.query,
    category: clearCategory ? null : (category ?? this.category),
    status: clearStatus ? null : (status ?? this.status),
    sort: sort ?? this.sort,
  );
}

final challengeQueryProvider =
    NotifierProvider<ChallengeQueryController, ChallengeQuery>(
      ChallengeQueryController.new,
    );

class ChallengeQueryController extends Notifier<ChallengeQuery> {
  @override
  ChallengeQuery build() => const ChallengeQuery();

  void setQuery(String query) => state = state.copyWith(query: query);

  void setCategory(DemoChallengeCategory? category) => state = state.copyWith(
    category: category,
    clearCategory: category == null,
  );

  void setStatus(DemoChallengeStatus? status) =>
      state = state.copyWith(status: status, clearStatus: status == null);

  void setSort(DemoChallengeSort sort) => state = state.copyWith(sort: sort);

  void clear() => state = const ChallengeQuery();
}

final demoChallengesProvider = FutureProvider<List<DemoChallenge>>((ref) async {
  final query = ref.watch(challengeQueryProvider);
  return ref
      .watch(challengeRepositoryProvider)
      .search(
        query: query.query,
        category: query.category,
        status: query.status,
        sort: query.sort,
      );
});
