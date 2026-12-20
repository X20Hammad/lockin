// Central demo challenge action permissions.

import '../../auth/domain/admin_user.dart';

abstract final class DemoChallengeActions {
  static bool canManage(AdminUser? admin) =>
      admin?.hasPermission(AdminPermission.manageChallenges) ?? false;
}
