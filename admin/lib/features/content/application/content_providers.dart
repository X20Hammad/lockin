// Riverpod providers for demo content management.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_content_repository.dart';
import '../domain/demo_content.dart';

final class ContentQuery {
  const ContentQuery({
    this.query = '',
    this.type,
    this.status,
    this.sort = DemoContentSort.newest,
  });

  final String query;
  final DemoContentType? type;
  final DemoContentStatus? status;
  final DemoContentSort sort;

  ContentQuery copyWith({
    String? query,
    DemoContentType? type,
    bool clearType = false,
    DemoContentStatus? status,
    bool clearStatus = false,
    DemoContentSort? sort,
  }) => ContentQuery(
    query: query ?? this.query,
    type: clearType ? null : (type ?? this.type),
    status: clearStatus ? null : (status ?? this.status),
    sort: sort ?? this.sort,
  );
}

final contentQueryProvider =
    NotifierProvider<ContentQueryController, ContentQuery>(
      ContentQueryController.new,
    );

class ContentQueryController extends Notifier<ContentQuery> {
  @override
  ContentQuery build() => const ContentQuery();

  void setQuery(String query) => state = state.copyWith(query: query);

  void setType(DemoContentType? type) =>
      state = state.copyWith(type: type, clearType: type == null);

  void setStatus(DemoContentStatus? status) =>
      state = state.copyWith(status: status, clearStatus: status == null);

  void setSort(DemoContentSort sort) => state = state.copyWith(sort: sort);

  void clear() => state = const ContentQuery();
}

final demoContentProvider = FutureProvider<List<DemoContentItem>>((ref) async {
  final query = ref.watch(contentQueryProvider);
  return ref
      .watch(contentRepositoryProvider)
      .search(
        query: query.query,
        type: query.type,
        status: query.status,
        sort: query.sort,
      );
});
