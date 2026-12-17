// Tests for deterministic demo feedback repository behavior.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/auth/domain/admin_user.dart';
import 'package:lockin_admin/features/feedback/data/demo_feedback_repository.dart';
import 'package:lockin_admin/features/feedback/domain/demo_feedback.dart';

const admin = AdminUser(
  id: 'ADM-2002',
  email: 'admin@lockin.local',
  displayName: 'Zara Ali',
  role: AdminRole.admin,
);

void main() {
  test('feedback search and filtering work', () async {
    final repository = DemoFeedbackRepository();
    final results = await repository.search(
      query: 'challenge',
      category: DemoFeedbackCategory.featureSuggestion,
      sort: DemoFeedbackSort.rating,
    );
    expect(results, hasLength(1));
  });

  test('feedback status and internal notes mutate session data', () async {
    final repository = DemoFeedbackRepository();
    var item = await repository.updateStatus(
      id: 'FDB-1002',
      status: DemoFeedbackStatus.planned,
      actor: admin,
    );
    expect(item.status, DemoFeedbackStatus.planned);
    item = await repository.addNote(
      id: 'FDB-1002',
      note: 'Demonstration follow-up note',
      actor: admin,
    );
    expect(item.internalNotes, contains('Demonstration follow-up note'));
  });

  test('blank internal feedback notes are rejected', () async {
    final repository = DemoFeedbackRepository();
    await expectLater(
      repository.addNote(id: 'FDB-1001', note: '', actor: admin),
      throwsArgumentError,
    );
  });

  test('support cannot mutate feedback', () async {
    const support = AdminUser(
      id: 'SUP-4001',
      email: 'support@lockin.local',
      displayName: 'Omar Siddiqui',
      role: AdminRole.support,
    );
    final repository = DemoFeedbackRepository();
    await expectLater(
      repository.updateStatus(
        id: 'FDB-1001',
        status: DemoFeedbackStatus.reviewed,
        actor: support,
      ),
      throwsStateError,
    );
  });
}
