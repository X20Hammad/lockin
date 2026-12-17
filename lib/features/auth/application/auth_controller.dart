// Authentication state controller and operation boundary.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_state.dart';
import '../domain/lockin_user.dart';

/// Exposes provider-independent authentication state throughout the app.
final authControllerProvider =
    NotifierProvider<AuthController, LockinAuthState>(AuthController.new);

/// Coordinates authentication operations while keeping guest/local mode intact.
class AuthController extends Notifier<LockinAuthState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);
  StreamSubscription<LockinAuthState>? _authSubscription;

  @override
  LockinAuthState build() {
    final initial = _repository.getInitialState();
    _authSubscription?.cancel();
    _authSubscription = _repository.authStateChanges().listen((auth) {
      state = auth.copyWith(isLoading: false, clearError: true);
    });
    ref.onDispose(() {
      _authSubscription?.cancel();
    });
    return initial;
  }

  /// Enters guest mode without clearing or migrating local data.
  Future<void> continueAsGuest() async {
    await _run(() => _repository.continueAsGuest());
  }

  /// Reserved for the future provider implementation.
  Future<void> signIn({required String email, required String password}) async {
    await _run(() async {
      final user = await _repository.signIn(email: email, password: password);
      state = LockinAuthState(mode: AuthMode.authenticated, user: user);
    });
  }

  /// Reserved for the future provider implementation.
  Future<void> signUp({required String email, required String password}) async {
    await _run(() async {
      final user = await _repository.signUp(email: email, password: password);
      state = LockinAuthState(mode: AuthMode.authenticated, user: user);
    });
  }

  /// Reserved for the future password-reset provider implementation.
  Future<void> sendPasswordReset({required String email}) async {
    await _run(() => _repository.sendPasswordReset(email: email));
  }

  /// Returns to guest/local mode while preserving local Drift and preferences.
  Future<void> signOut() async {
    await _run(() async {
      await _repository.signOut();
      state = LockinAuthState.guest;
    });
  }

  Future<void> sendEmailVerification() async {
    await _run(() => _repository.sendEmailVerification());
  }

  Future<bool> refreshEmailVerification() async {
    LockinUser? user;
    await _run(() async {
      user = await _repository.refreshEmailVerification();
      if (user != null) {
        state = LockinAuthState(mode: AuthMode.authenticated, user: user);
      }
    });
    return user?.emailVerified ?? false;
  }

  Future<void> _run(FutureOr<void> Function() operation) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await operation();
    } catch (error) {
      final message = error is AuthenticationNotImplementedException
          ? error.message
          : error.toString();
      state = state.copyWith(isLoading: false, error: message);
      rethrow;
    } finally {
      if (state.isLoading) {
        state = state.copyWith(isLoading: false);
      }
    }
  }
}
