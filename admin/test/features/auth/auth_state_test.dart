// Tests for demo admin authentication state transitions.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin_admin/features/auth/domain/admin_auth_state.dart';
import 'package:lockin_admin/features/auth/domain/admin_user.dart';

void main() {
  test('signed out state has no authenticated user', () {
    expect(AdminAuthState.signedOut.isAuthenticated, isFalse);
  });

  test('authenticated state exposes its admin user', () {
    const user = AdminUser(
      id: 'demo',
      email: 'demo@lockin.local',
      displayName: 'Demo',
      role: AdminRole.admin,
    );
    const state = AdminAuthState(user: user);
    expect(state.isAuthenticated, isTrue);
    expect(state.user, same(user));
  });
}
