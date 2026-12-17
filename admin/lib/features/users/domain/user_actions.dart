// Central demo action permission and signed-in-admin protection rules.

import '../../auth/domain/admin_user.dart';
import 'demo_user.dart';

abstract final class DemoUserActions {
  static bool canManage(AdminUser? admin) =>
      admin?.hasPermission(AdminPermission.manageUsers) ?? false;

  static bool isSignedInAdmin(DemoManagedUser user, String signedInUserId) =>
      user.id == signedInUserId;

  static bool canChangeStatus(
    AdminUser? admin,
    DemoManagedUser user,
    String signedInUserId,
  ) => canManage(admin) && !isSignedInAdmin(user, signedInUserId);

  static bool canChangeRole(
    AdminUser? admin,
    DemoManagedUser user,
    String signedInUserId,
  ) => canChangeStatus(admin, user, signedInUserId);

  static bool canResetPassword(
    AdminUser? admin,
    DemoManagedUser user,
    String signedInUserId,
  ) => canChangeStatus(admin, user, signedInUserId);

  static bool canDelete(
    AdminUser? admin,
    DemoManagedUser user,
    String signedInUserId,
  ) => canChangeStatus(admin, user, signedInUserId);
}
