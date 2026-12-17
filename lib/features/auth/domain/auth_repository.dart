// Authentication repository boundary for future provider implementations.

import 'lockin_user.dart';
import 'auth_state.dart';

/// Thrown when authentication UI is used before a provider is implemented.
final class AuthenticationNotImplementedException implements Exception {
  /// Creates an authentication limitation exception.
  const AuthenticationNotImplementedException(this.message);

  /// User-facing explanation.
  final String message;

  @override
  String toString() => message;
}

/// Provider-independent authentication and guest-mode contract.
abstract interface class AuthRepository {
  /// Returns the initial state, including persisted guest/local mode.
  LockinAuthState getInitialState();

  /// Observes authentication changes for GoRouter and UI consumers.
  Stream<LockinAuthState> authStateChanges();

  /// Continues with the existing offline-first local experience.
  Future<void> continueAsGuest();

  /// Signs in with email and password.
  ///
  /// Implemented by a future provider such as Firebase in Stage C.
  Future<LockinUser> signIn({required String email, required String password});

  /// Creates an account with email and password.
  Future<LockinUser> signUp({required String email, required String password});

  /// Sends a password-reset request.
  Future<void> sendPasswordReset({required String email});

  /// Sends a fresh email-verification message to the current account.
  Future<void> sendEmailVerification();

  /// Reloads the current Firebase user and returns its current state.
  Future<LockinUser?> refreshEmailVerification();

  /// Future migration boundary for associating existing local data with [user].
  ///
  /// This must be an explicit, reviewed synchronization operation; it must not
  /// silently replace or erase the user's local Drift database.
  Future<void> migrateGuestDataForUser({required LockinUser user});

  /// Signs out while preserving existing local productivity data.
  Future<void> signOut();
}
