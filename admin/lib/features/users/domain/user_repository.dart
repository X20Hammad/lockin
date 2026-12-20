// Repository boundary for deterministic demo user management.

import 'demo_user.dart';

abstract interface class UserRepository {
  Future<List<DemoManagedUser>> loadUsers();
  Future<DemoManagedUser?> getUser(String id);
  Future<List<DemoManagedUser>> searchAndSort({
    required String query,
    DemoUserStatus? status,
    DemoUserRole? role,
    required DemoUserSort sort,
  });
  Future<DemoManagedUser> updateStatus(String id, DemoUserStatus status);
  Future<DemoManagedUser> updateRole(String id, DemoUserRole role);
  Future<void> resetPassword(String id);
  Future<void> deleteUser(String id);
}
