// Centralized demo report action permissions.

import '../../auth/domain/admin_user.dart';

abstract final class DemoReportActions {
  static bool canView(AdminUser? admin) =>
      admin?.hasPermission(AdminPermission.reviewReports) ?? false;

  static bool canManage(AdminUser? admin) {
    if (admin == null) return false;
    return admin.role == AdminRole.superAdmin ||
        admin.role == AdminRole.admin ||
        admin.role == AdminRole.moderator;
  }

  static bool canModifyProtectedAccount(AdminUser? admin, String? reportedId) {
    if (admin == null) return false;
    if (reportedId == null) return true;
    return !reportedId.contains('ADM-2001') &&
        !reportedId.contains('demo-local-admin');
  }
}
