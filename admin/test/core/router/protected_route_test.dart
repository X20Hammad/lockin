// Tests for the protected-route permission mapping helper.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/core/router/route_names.dart';
import 'package:lockin_admin/features/auth/domain/admin_user.dart';

String? demoProtectedRedirect({
  required String path,
  required AdminUser? user,
}) {
  if (user == null) return AdminRoutes.login;
  final permission = switch (path) {
    AdminRoutes.users => AdminPermission.viewUsers,
    AdminRoutes.content => AdminPermission.manageContent,
    AdminRoutes.challenges => AdminPermission.manageChallenges,
    AdminRoutes.reports => AdminPermission.reviewReports,
    AdminRoutes.analytics => AdminPermission.viewAnalytics,
    AdminRoutes.settings => AdminPermission.manageSystemSettings,
    _ => AdminPermission.viewDashboard,
  };
  return user.hasPermission(permission) ? null : AdminRoutes.unauthorized;
}

void main() {
  test('signed-out users are redirected to login', () {
    expect(
      demoProtectedRedirect(path: AdminRoutes.dashboard, user: null),
      AdminRoutes.login,
    );
  });

  test('support cannot open settings', () {
    const user = AdminUser(
      id: 'support',
      email: 'support@lockin.local',
      displayName: 'Support',
      role: AdminRole.support,
    );
    expect(
      demoProtectedRedirect(path: AdminRoutes.settings, user: user),
      AdminRoutes.unauthorized,
    );
  });

  test('admin can open dashboard', () {
    const user = AdminUser(
      id: 'admin',
      email: 'admin@lockin.local',
      displayName: 'Admin',
      role: AdminRole.admin,
    );
    expect(
      demoProtectedRedirect(path: AdminRoutes.dashboard, user: user),
      isNull,
    );
  });
}
