// Authentication state transitions for the Admin app.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_admin_auth_repository.dart';
import '../domain/admin_auth_state.dart';

final adminAuthControllerProvider =
    AsyncNotifierProvider<AdminAuthController, AdminAuthState>(
      AdminAuthController.new,
    );

class AdminAuthController extends AsyncNotifier<AdminAuthState> {
  @override
  Future<AdminAuthState> build() =>
      ref.read(adminAuthRepositoryProvider).getInitialState();

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref
          .read(adminAuthRepositoryProvider)
          .login(email: email, password: password);
    });
  }

  Future<void> logout() async {
    await ref.read(adminAuthRepositoryProvider).logout();
    state = const AsyncData(AdminAuthState.signedOut);
  }
}
