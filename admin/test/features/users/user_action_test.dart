// Tests for permission and signed-in-admin action protection.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/auth/domain/admin_user.dart';
import 'package:lockin_admin/features/users/domain/demo_user.dart';
import 'package:lockin_admin/features/users/domain/user_actions.dart';

DemoManagedUser _user() => DemoManagedUser(
  id: 'USR-1001',
  fullName: 'Aisha Khan',
  email: 'aisha@example.com',
  role: DemoUserRole.user,
  status: DemoUserStatus.active,
  registeredAt: DateTime.utc(2025),
  lastActiveAt: DateTime.utc(2026),
  tasksCompleted: 20,
  habitsTracked: 4,
  focusSessions: 5,
  booksSaved: 2,
  activity: const [],
);

void main() {
  test('admin can manage another demo user', () {
    const admin = AdminUser(
      id: 'admin',
      email: 'admin@lockin.local',
      displayName: 'Admin',
      role: AdminRole.admin,
    );
    expect(DemoUserActions.canDelete(admin, _user(), 'ADM-2001'), isTrue);
  });

  test('signed-in demo admin cannot delete itself', () {
    const admin = AdminUser(
      id: 'admin',
      email: 'superadmin@lockin.local',
      displayName: 'Lockin Demo Admin',
      role: AdminRole.superAdmin,
    );
    final self = DemoManagedUser(
      id: 'ADM-2001',
      fullName: 'Lockin Demo Admin',
      email: 'superadmin@lockin.local',
      role: DemoUserRole.superAdmin,
      status: DemoUserStatus.active,
      registeredAt: DateTime.utc(2025),
      lastActiveAt: DateTime.utc(2026),
      tasksCompleted: 220,
      habitsTracked: 12,
      focusSessions: 74,
      booksSaved: 8,
      activity: const [],
    );
    expect(DemoUserActions.canDelete(admin, self, self.id), isFalse);
  });

  test('support cannot manage demo users', () {
    const support = AdminUser(
      id: 'support',
      email: 'support@lockin.local',
      displayName: 'Support',
      role: AdminRole.support,
    );
    expect(
      DemoUserActions.canChangeRole(support, _user(), 'SUP-4001'),
      isFalse,
    );
  });
}
