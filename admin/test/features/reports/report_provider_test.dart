// Tests for report and feedback Riverpod query providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/feedback/application/feedback_providers.dart';
import 'package:lockin_admin/features/feedback/domain/demo_feedback.dart';
import 'package:lockin_admin/features/reports/application/report_providers.dart';
import 'package:lockin_admin/features/reports/domain/demo_report.dart';

void main() {
  test('report providers apply search and status filters', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(reportQueryProvider.notifier).setQuery('Aisha');
    container
        .read(reportQueryProvider.notifier)
        .setStatus(DemoReportStatus.open);
    final results = await container.read(demoReportsProvider.future);
    expect(results, hasLength(1));
    expect(results.single.id, 'RPT-1001');
  });

  test('feedback providers apply category and status filters', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(feedbackQueryProvider.notifier)
        .setCategory(DemoFeedbackCategory.featureSuggestion);
    container
        .read(feedbackQueryProvider.notifier)
        .setStatus(DemoFeedbackStatus.planned);
    final results = await container.read(demoFeedbackProvider.future);
    expect(results, hasLength(1));
    expect(results.single.id, 'FDB-1001');
  });
}
