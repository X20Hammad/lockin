// Replaceable demo authentication repository boundary.

import 'admin_auth_state.dart';

abstract interface class AdminAuthRepository {
  Future<AdminAuthState> getInitialState();
  Future<AdminAuthState> login({
    required String email,
    required String password,
  });
  Future<void> logout();
}
