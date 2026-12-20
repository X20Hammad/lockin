// Explicitly local demo authentication implementation, not production security.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/shared_preferences_provider.dart';
import '../domain/admin_auth_repository.dart';
import '../domain/admin_auth_state.dart';
import '../domain/admin_user.dart';

final adminAuthRepositoryProvider = Provider<AdminAuthRepository>((ref) {
  return DemoAdminAuthRepository(ref.watch(sharedPreferencesProvider));
});

final class DemoAdminAuthRepository implements AdminAuthRepository {
  DemoAdminAuthRepository(this.preferences);

  final SharedPreferences preferences;
  static const _sessionKey = 'lockin_admin_demo_session';
  static const _roleKey = 'lockin_admin_demo_role';

  @override
  Future<AdminAuthState> getInitialState() async {
    if (preferences.getBool(_sessionKey) != true) {
      return AdminAuthState.signedOut;
    }
    final roleName = preferences.getString(_roleKey) ?? 'superAdmin';
    final role = switch (roleName) {
      'admin' => AdminRole.admin,
      'moderator' => AdminRole.moderator,
      'support' => AdminRole.support,
      _ => AdminRole.superAdmin,
    };
    return AdminAuthState(user: _user(role));
  }

  @override
  Future<AdminAuthState> login({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw ArgumentError('Enter an email and password.');
    }
    if (password != 'demo123') {
      throw ArgumentError('Use demo123 for this local demo account.');
    }
    final clean = email.trim().toLowerCase();
    final role = clean.contains('superadmin')
        ? AdminRole.superAdmin
        : clean.contains('moderator')
        ? AdminRole.moderator
        : clean.contains('support')
        ? AdminRole.support
        : clean.contains('admin')
        ? AdminRole.admin
        : AdminRole.superAdmin;
    await preferences.setBool(_sessionKey, true);
    await preferences.setString(_roleKey, role.name);
    return AdminAuthState(user: _user(role));
  }

  @override
  Future<void> logout() async {
    await preferences.remove(_sessionKey);
    await preferences.remove(_roleKey);
  }

  AdminUser _user(AdminRole role) => AdminUser(
    id: 'demo-local-admin',
    email: 'demo@lockin.local',
    displayName: 'Lockin Demo Admin',
    role: role,
  );
}
