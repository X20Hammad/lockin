// Replaceable demo feedback repository contract.

import '../../auth/domain/admin_user.dart';
import 'demo_feedback.dart';

abstract interface class FeedbackRepository {
  Future<List<DemoFeedback>> load();
  Future<DemoFeedback?> get(String id);
  Future<List<DemoFeedback>> search({
    required String query,
    DemoFeedbackCategory? category,
    DemoFeedbackStatus? status,
    required DemoFeedbackSort sort,
  });
  Future<DemoFeedback> updateStatus({
    required String id,
    required DemoFeedbackStatus status,
    required AdminUser actor,
  });
  Future<DemoFeedback> addNote({
    required String id,
    required String note,
    required AdminUser actor,
  });
}
