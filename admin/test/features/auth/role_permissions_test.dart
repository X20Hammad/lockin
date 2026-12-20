// Tests for admin demo role and permission logic.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/auth/domain/admin_user.dart';

void main() {
  test('super admin has every permission', () {
    final user = AdminUser(
      id: '1',
      email: 'demo@lockin.local',
      displayName: 'Demo',
      role: AdminRole.superAdmin,
    );
    expect(user.hasPermission(AdminPermission.manageSystemSettings), isTrue);
  });

  test('support role has limited permission', () {
    final user = AdminUser(
      id: '2',
      email: 'support@lockin.local',
      displayName: 'Support',
      role: AdminRole.support,
    );
    expect(user.hasPermission(AdminPermission.viewDashboard), isTrue);
    expect(user.hasPermission(AdminPermission.manageUsers), isFalse);
    expect(user.hasPermission(AdminPermission.manageSystemSettings), isFalse);
  });

  test('moderator can review content and reports', () {
    final permissions = AdminPermissions.forRole(AdminRole.moderator);
    expect(permissions.contains(AdminPermission.manageContent), isTrue);
    expect(permissions.contains(AdminPermission.reviewReports), isTrue);
  });
}
