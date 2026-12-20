// Replaceable demo report repository contract.

import '../../auth/domain/admin_user.dart';
import 'demo_report.dart';

abstract interface class ReportRepository {
  Future<List<DemoReport>> load();
  Future<DemoReport?> get(String id);
  Future<List<DemoReport>> search({
    required String query,
    DemoReportCategory? category,
    DemoReportPriority? priority,
    DemoReportStatus? status,
    required DemoReportSort sort,
  });
  Future<DemoReport> assign({
    required String id,
    required String moderator,
    required AdminUser actor,
  });
  Future<DemoReport> updatePriority({
    required String id,
    required DemoReportPriority priority,
    required AdminUser actor,
  });
  Future<DemoReport> updateStatus({
    required String id,
    required DemoReportStatus status,
    required AdminUser actor,
  });
  Future<DemoReport> addNote({
    required String id,
    required String note,
    required AdminUser actor,
  });
}
