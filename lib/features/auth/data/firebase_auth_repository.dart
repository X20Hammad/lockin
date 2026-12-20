// Firebase Email/Password authentication repository for the mobile app.

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/auth_repository.dart';
import '../domain/auth_state.dart';
import '../domain/lockin_user.dart';

/// Safe authentication error shown to Lockin users.
final class LockinAuthException implements Exception {
  const LockinAuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract final class FirebaseAuthErrorMapper {
  static LockinAuthException map(Object error) {
    if (error is! FirebaseAuthException) {
      return const LockinAuthException(
        'Could not complete authentication. Check your connection and try again.',
      );
    }
    return switch (error.code) {
      'invalid-email' => const LockinAuthException(
        'Enter a valid email address.',
      ),
      'user-disabled' => const LockinAuthException(
        'This account is unavailable.',
      ),
      'user-not-found' || 'invalid-credential' || 'wrong-password' =>
        const LockinAuthException('The email or password is incorrect.'),
      'email-already-in-use' => const LockinAuthException(
        'An account already uses this email.',
      ),
      'weak-password' => const LockinAuthException(
        'Use a stronger password with at least 6 characters.',
      ),
      'too-many-requests' => const LockinAuthException(
        'Too many attempts. Wait briefly and try again.',
      ),
      'network-request-failed' => const LockinAuthException(
        'Check your internet connection and try again.',
      ),
      _ => const LockinAuthException(
        'Could not complete authentication. Please try again.',
      ),
    };
  }
}

final class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({required this._auth, required this._preferences});

  final FirebaseAuth _auth;
  final SharedPreferences _preferences;
  static const _guestModeKey = 'lockin_auth_guest_mode';

  @override
  LockinAuthState getInitialState() {
    final current = _auth.currentUser;
    if (current != null) {
      return LockinAuthState(
        mode: AuthMode.authenticated,
        user: _mapUser(current),
      );
    }
    return LockinAuthState.guest;
  }

  @override
  Stream<LockinAuthState> authStateChanges() {
    return _auth.authStateChanges().map((user) {
      if (user == null) return LockinAuthState.guest;
      return LockinAuthState(
        mode: AuthMode.authenticated,
        user: _mapUser(user),
      );
    });
  }

  @override
  Future<void> continueAsGuest() async {
    await _preferences.setBool(_guestModeKey, true);
    if (_auth.currentUser != null) await _auth.signOut();
  }

  @override
  Future<LockinUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _preferences.setBool(_guestModeKey, false);
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const LockinAuthException(
          'Could not retrieve the authenticated account.',
        );
      }
      return _mapUser(user);
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    } on LockinAuthException {
      rethrow;
    } catch (_) {
      throw FirebaseAuthErrorMapper.map(Object());
    }
  }

  @override
  Future<LockinUser> signUp({
    required String email,
    required String password,
  }) async {
    try {
      await _preferences.setBool(_guestModeKey, false);
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const LockinAuthException('Could not create the account.');
      }
      await user.sendEmailVerification();
      return _mapUser(user);
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    } on LockinAuthException {
      rethrow;
    } catch (_) {
      throw FirebaseAuthErrorMapper.map(Object());
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      if (error.code == 'network-request-failed') {
        throw FirebaseAuthErrorMapper.map(error);
      }
      // Firebase account existence should not be disclosed for password recovery.
      if (error.code == 'user-not-found') return;
      if (error.code == 'invalid-email') {
        throw const LockinAuthException('Enter a valid email address.');
      }
      throw const LockinAuthException(
        'The reset request could not be completed. Please try again.',
      );
    } catch (_) {
      throw const LockinAuthException(
        'Could not send the reset request. Check your connection and try again.',
      );
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const LockinAuthException(
        'Sign in again before requesting verification.',
      );
    }
    if (user.emailVerified) return;
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    } catch (_) {
      throw const LockinAuthException(
        'Could not send a verification email. Check your connection and try again.',
      );
    }
  }

  @override
  Future<LockinUser?> refreshEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      await user.reload();
      final refreshed = _auth.currentUser;
      return refreshed == null ? null : _mapUser(refreshed);
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    } catch (_) {
      throw const LockinAuthException(
        'Could not refresh verification status. Please try again.',
      );
    }
  }

  @override
  Future<void> migrateGuestDataForUser({required LockinUser user}) async {}

  @override
  Future<void> signOut() async {
    await _preferences.setBool(_guestModeKey, true);
    await _auth.signOut();
  }

  LockinUser _mapUser(User user) => LockinUser(
    id: user.uid,
    email: user.email ?? '',
    displayName: user.displayName,
    emailVerified: user.emailVerified,
  );
}
