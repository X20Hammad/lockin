// Riverpod providers for demo feedback filtering.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_feedback_repository.dart';
import '../domain/demo_feedback.dart';

final class FeedbackQuery {
  const FeedbackQuery({
    this.query = '',
    this.category,
    this.status,
    this.sort = DemoFeedbackSort.newest,
  });

  final String query;
  final DemoFeedbackCategory? category;
  final DemoFeedbackStatus? status;
  final DemoFeedbackSort sort;

  FeedbackQuery copyWith({
    String? query,
    DemoFeedbackCategory? category,
    bool clearCategory = false,
    DemoFeedbackStatus? status,
    bool clearStatus = false,
    DemoFeedbackSort? sort,
  }) => FeedbackQuery(
    query: query ?? this.query,
    category: clearCategory ? null : (category ?? this.category),
    status: clearStatus ? null : (status ?? this.status),
    sort: sort ?? this.sort,
  );
}

final feedbackQueryProvider =
    NotifierProvider<FeedbackQueryController, FeedbackQuery>(
      FeedbackQueryController.new,
    );

final class FeedbackQueryController extends Notifier<FeedbackQuery> {
  @override
  FeedbackQuery build() => const FeedbackQuery();

  void setQuery(String value) => state = state.copyWith(query: value);
  void setCategory(DemoFeedbackCategory? value) =>
      state = state.copyWith(category: value, clearCategory: value == null);
  void setStatus(DemoFeedbackStatus? value) =>
      state = state.copyWith(status: value, clearStatus: value == null);
  void setSort(DemoFeedbackSort value) => state = state.copyWith(sort: value);
  void clear() => state = const FeedbackQuery();
}

final demoFeedbackProvider = FutureProvider<List<DemoFeedback>>((ref) async {
  final query = ref.watch(feedbackQueryProvider);
  return ref
      .watch(feedbackRepositoryProvider)
      .search(
        query: query.query,
        category: query.category,
        status: query.status,
        sort: query.sort,
      );
});

final allDemoFeedbackProvider = FutureProvider<List<DemoFeedback>>(
  (ref) => ref.watch(feedbackRepositoryProvider).load(),
);
