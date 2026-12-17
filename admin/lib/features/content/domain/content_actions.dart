// Central demo content action permissions.

import '../../auth/domain/admin_user.dart';

abstract final class DemoContentActions {
  static bool canManage(AdminUser? admin) =>
      admin?.hasPermission(AdminPermission.manageContent) ?? false;
}
