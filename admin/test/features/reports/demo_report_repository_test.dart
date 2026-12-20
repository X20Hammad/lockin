// Tests for deterministic demo report repository behavior.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/auth/domain/admin_user.dart';
import 'package:lockin_admin/features/reports/data/demo_report_repository.dart';
import 'package:lockin_admin/features/reports/domain/demo_report.dart';

const admin = AdminUser(
  id: 'ADM-2002',
  email: 'admin@lockin.local',
  displayName: 'Zara Ali',
  role: AdminRole.admin,
);

const support = AdminUser(
  id: 'SUP-4001',
  email: 'support@lockin.local',
  displayName: 'Omar Siddiqui',
  role: AdminRole.support,
);

void main() {
  test('report search and filtering work deterministically', () async {
    final repository = DemoReportRepository();
    final results = await repository.search(
      query: 'Aisha',
      category: DemoReportCategory.inappropriateContent,
      sort: DemoReportSort.newest,
    );
    expect(results, hasLength(1));
    expect(results.single.id, 'RPT-1001');
  });

  test('priority, status, assignment, and notes update report', () async {
    final repository = DemoReportRepository();
    await repository.updatePriority(
      id: 'RPT-1001',
      priority: DemoReportPriority.critical,
      actor: admin,
    );
    await repository.updateStatus(
      id: 'RPT-1001',
      status: DemoReportStatus.underReview,
      actor: admin,
    );
    await repository.assign(
      id: 'RPT-1001',
      moderator: 'Mina Zafar (MOD-3001)',
      actor: admin,
    );
    final updated = await repository.addNote(
      id: 'RPT-1001',
      note: 'Keep this internal.',
      actor: admin,
    );
    expect(updated.priority, DemoReportPriority.critical);
    expect(updated.status, DemoReportStatus.underReview);
    expect(updated.assignedModerator, 'Mina Zafar (MOD-3001)');
    expect(updated.internalNotes, contains('Keep this internal.'));
    expect(updated.history.last.action, 'Added an internal note');
  });

  test('support cannot mutate reports', () async {
    final repository = DemoReportRepository();
    await expectLater(
      repository.updateStatus(
        id: 'RPT-1001',
        status: DemoReportStatus.resolved,
        actor: support,
      ),
      throwsStateError,
    );
  });

  test('protected signed-in admin report cannot be modified', () async {
    final repository = DemoReportRepository();
    await expectLater(
      repository.updateStatus(
        id: 'RPT-1004',
        status: DemoReportStatus.resolved,
        actor: const AdminUser(
          id: 'demo-local-admin',
          email: 'demo@lockin.local',
          displayName: 'Lockin Demo Admin',
          role: AdminRole.superAdmin,
        ),
      ),
      throwsStateError,
    );
  });

  test('internal note validation rejects blank notes', () async {
    final repository = DemoReportRepository();
    await expectLater(
      repository.addNote(id: 'RPT-1001', note: ' ', actor: admin),
      throwsArgumentError,
    );
  });
}
