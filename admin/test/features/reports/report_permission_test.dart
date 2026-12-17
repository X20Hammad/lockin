// Tests for centralized report and feedback action permissions.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/auth/domain/admin_user.dart';
import 'package:lockin_admin/features/reports/domain/report_actions.dart';

void main() {
  test('super admin, admin, and moderator can manage', () {
    for (final role in [
      AdminRole.superAdmin,
      AdminRole.admin,
      AdminRole.moderator,
    ]) {
      final admin = AdminUser(
        id: 'admin',
        email: 'demo@lockin.local',
        displayName: 'Demo Admin',
        role: role,
      );
      expect(DemoReportActions.canManage(admin), isTrue);
    }
  });

  test('support can view but cannot manage', () {
    const support = AdminUser(
      id: 'SUP-4001',
      email: 'support@lockin.local',
      displayName: 'Support',
      role: AdminRole.support,
    );
    expect(DemoReportActions.canView(support), isTrue);
    expect(DemoReportActions.canManage(support), isFalse);
  });

  test('signed-in demo admin identity is protected', () {
    const admin = AdminUser(
      id: 'demo-local-admin',
      email: 'demo@lockin.local',
      displayName: 'Lockin Demo Admin',
      role: AdminRole.superAdmin,
    );
    expect(
      DemoReportActions.canModifyProtectedAccount(
        admin,
        'Aisha Khan (USR-1001)',
      ),
      isTrue,
    );
    expect(
      DemoReportActions.canModifyProtectedAccount(
        admin,
        'Lockin Demo Admin (ADM-2001)',
      ),
      isFalse,
    );
  });
}
