// Local guest-mode implementation and authentication integration boundary.

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/shared_preferences_provider.dart';
import '../../../core/firebase/firebase_status.dart';
import 'firebase_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_state.dart';
import '../domain/lockin_user.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for the authentication repository implementation.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  final status = ref.watch(firebaseStatusProvider);
  if (status.isConnected) {
    return FirebaseAuthRepository(
      auth: FirebaseAuth.instance,
      preferences: preferences,
    );
  }
  final repository = LocalAuthRepository(preferences);
  ref.onDispose(repository.dispose);
  return repository;
});

/// Module 1 implementation that persists guest mode without credentials.
///
/// Real sign-in, sign-up, reset, and sign-out operations remain intentionally
/// unimplemented until a provider is connected in a later roadmap module.
final class LocalAuthRepository implements AuthRepository {
  /// Creates a local guest-mode repository.
  LocalAuthRepository(this._preferences);

  final SharedPreferences _preferences;
  final StreamController<LockinAuthState> _authChanges =
      StreamController<LockinAuthState>.broadcast();

  static const _guestModeKey = 'lockin_auth_guest_mode';

  @override
  LockinAuthState getInitialState() {
    // A false or missing guest preference still starts in guest/local mode.
    _preferences.getBool(_guestModeKey);
    return LockinAuthState.guest;
  }

  @override
  Stream<LockinAuthState> authStateChanges() => _authChanges.stream;

  /// Releases the local state stream when the provider is disposed.
  void dispose() {
    _authChanges.close();
  }

  @override
  Future<void> continueAsGuest() async {
    await _preferences.setBool(_guestModeKey, true);
    _authChanges.add(LockinAuthState.guest);
  }

  @override
  Future<LockinUser> signIn({required String email, required String password}) {
    throw const AuthenticationNotImplementedException(
      'Account sign-in is not available yet. Local mode remains fully usable.',
    );
  }

  @override
  Future<LockinUser> signUp({required String email, required String password}) {
    throw const AuthenticationNotImplementedException(
      'Account creation is not available yet. You can continue in local mode.',
    );
  }

  @override
  Future<void> sendPasswordReset({required String email}) {
    throw const AuthenticationNotImplementedException(
      'Password reset is not available until account authentication is enabled.',
    );
  }

  @override
  Future<void> sendEmailVerification() {
    throw const AuthenticationNotImplementedException(
      'Email verification is unavailable until account authentication is enabled.',
    );
  }

  @override
  Future<LockinUser?> refreshEmailVerification() async => null;

  @override
  Future<void> migrateGuestDataForUser({required LockinUser user}) {
    throw const AuthenticationNotImplementedException(
      'Guest-data migration is not available until account synchronization is implemented.',
    );
  }

  @override
  Future<void> signOut() async {
    await continueAsGuest();
  }
}
