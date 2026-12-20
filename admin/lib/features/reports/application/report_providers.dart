// Riverpod providers for demo report filtering and mutations.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_report_repository.dart';
import '../domain/demo_report.dart';

final class ReportQuery {
  const ReportQuery({
    this.query = '',
    this.category,
    this.priority,
    this.status,
    this.sort = DemoReportSort.newest,
  });

  final String query;
  final DemoReportCategory? category;
  final DemoReportPriority? priority;
  final DemoReportStatus? status;
  final DemoReportSort sort;

  ReportQuery copyWith({
    String? query,
    DemoReportCategory? category,
    bool clearCategory = false,
    DemoReportPriority? priority,
    bool clearPriority = false,
    DemoReportStatus? status,
    bool clearStatus = false,
    DemoReportSort? sort,
  }) => ReportQuery(
    query: query ?? this.query,
    category: clearCategory ? null : (category ?? this.category),
    priority: clearPriority ? null : (priority ?? this.priority),
    status: clearStatus ? null : (status ?? this.status),
    sort: sort ?? this.sort,
  );
}

final reportQueryProvider =
    NotifierProvider<ReportQueryController, ReportQuery>(
      ReportQueryController.new,
    );

final class ReportQueryController extends Notifier<ReportQuery> {
  @override
  ReportQuery build() => const ReportQuery();

  void setQuery(String value) => state = state.copyWith(query: value);
  void setCategory(DemoReportCategory? value) =>
      state = state.copyWith(category: value, clearCategory: value == null);
  void setPriority(DemoReportPriority? value) =>
      state = state.copyWith(priority: value, clearPriority: value == null);
  void setStatus(DemoReportStatus? value) =>
      state = state.copyWith(status: value, clearStatus: value == null);
  void setSort(DemoReportSort value) => state = state.copyWith(sort: value);
  void clear() => state = const ReportQuery();
}

final demoReportsProvider = FutureProvider<List<DemoReport>>((ref) async {
  final query = ref.watch(reportQueryProvider);
  return ref
      .watch(reportRepositoryProvider)
      .search(
        query: query.query,
        category: query.category,
        priority: query.priority,
        status: query.status,
        sort: query.sort,
      );
});

final allDemoReportsProvider = FutureProvider<List<DemoReport>>(
  (ref) => ref.watch(reportRepositoryProvider).load(),
);
