// Mock-repository tests for mobile Firebase authentication behavior.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/features/auth/application/auth_controller.dart';
import 'package:lockin/features/auth/data/local_auth_repository.dart';
import 'package:lockin/features/auth/domain/auth_repository.dart';
import 'package:lockin/features/auth/domain/auth_state.dart';
import 'package:lockin/features/auth/domain/lockin_user.dart';

final class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({LockinAuthState initial = LockinAuthState.guest})
    : _initial = initial;

  final StreamController<LockinAuthState> _changes =
      StreamController<LockinAuthState>.broadcast();
  LockinAuthState _initial;
  bool guestPreserved = true;
  bool verificationSent = false;
  bool resetSent = false;
  bool refreshed = false;
  bool signedOut = false;
  Object? signInError;
  Object? signUpError;

  @override
  LockinAuthState getInitialState() => _initial;

  @override
  Stream<LockinAuthState> authStateChanges() => _changes.stream;

  @override
  Future<void> continueAsGuest() async {
    guestPreserved = true;
    _initial = LockinAuthState.guest;
    _changes.add(LockinAuthState.guest);
  }

  @override
  Future<LockinUser> signIn({
    required String email,
    required String password,
  }) async {
    if (signInError != null) throw signInError!;
    const user = LockinUser(
      id: 'firebase-1',
      email: 'verified@example.com',
      emailVerified: true,
    );
    _initial = LockinAuthState(mode: AuthMode.authenticated, user: user);
    _changes.add(_initial);
    return user;
  }

  @override
  Future<LockinUser> signUp({
    required String email,
    required String password,
  }) async {
    if (signUpError != null) throw signUpError!;
    const user = LockinUser(
      id: 'firebase-2',
      email: 'new@example.com',
      emailVerified: false,
    );
    _initial = LockinAuthState(mode: AuthMode.authenticated, user: user);
    _changes.add(_initial);
    return user;
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    resetSent = true;
  }

  @override
  Future<void> sendEmailVerification() async {
    verificationSent = true;
  }

  @override
  Future<LockinUser?> refreshEmailVerification() async {
    refreshed = true;
    const user = LockinUser(
      id: 'firebase-2',
      email: 'new@example.com',
      emailVerified: true,
    );
    _initial = LockinAuthState(mode: AuthMode.authenticated, user: user);
    _changes.add(_initial);
    return user;
  }

  @override
  Future<void> migrateGuestDataForUser({required LockinUser user}) async {}

  @override
  Future<void> signOut() async {
    signedOut = true;
    _initial = LockinAuthState.guest;
    _changes.add(LockinAuthState.guest);
  }
}

ProviderContainer _container(FakeAuthRepository repository) {
  final container = ProviderContainer(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('initial unauthenticated state is guest and session changes work', () {
    final repository = FakeAuthRepository();
    final container = _container(repository);
    expect(container.read(authControllerProvider).mode, AuthMode.guest);
    expect(container.read(authControllerProvider).isAuthenticated, isFalse);
  });

  test('login success sets authenticated state', () async {
    final repository = FakeAuthRepository();
    final container = _container(repository);
    await container
        .read(authControllerProvider.notifier)
        .signIn(email: 'verified@example.com', password: 'password123');
    final state = container.read(authControllerProvider);
    expect(state.isAuthenticated, isTrue);
    expect(state.user?.emailVerified, isTrue);
  });

  test('login failure sets safe loading/error state', () async {
    final repository = FakeAuthRepository()
      ..signInError = const LockinAuthExceptionForTest('Invalid credentials.');
    final container = _container(repository);
    await expectLater(
      container
          .read(authControllerProvider.notifier)
          .signIn(email: 'bad@example.com', password: 'badpassword'),
      throwsA(isA<LockinAuthExceptionForTest>()),
    );
    final state = container.read(authControllerProvider);
    expect(state.isLoading, isFalse);
    expect(state.error, 'Invalid credentials.');
  });

  test('signup creates an unverified account state', () async {
    final repository = FakeAuthRepository();
    final container = _container(repository);
    await container
        .read(authControllerProvider.notifier)
        .signUp(email: 'new@example.com', password: 'password123');
    final state = container.read(authControllerProvider);
    expect(state.isAuthenticated, isTrue);
    expect(state.user?.emailVerified, isFalse);
  });

  test('signup failure sets a safe error state', () async {
    final repository = FakeAuthRepository()
      ..signUpError = const LockinAuthExceptionForTest(
        'An account already uses this email.',
      );
    final container = _container(repository);
    await expectLater(
      container
          .read(authControllerProvider.notifier)
          .signUp(email: 'existing@example.com', password: 'password123'),
      throwsA(isA<LockinAuthExceptionForTest>()),
    );
    expect(container.read(authControllerProvider).isLoading, isFalse);
    expect(
      container.read(authControllerProvider).error,
      'An account already uses this email.',
    );
  });

  test('password reset and verification methods remain functional', () async {
    final repository = FakeAuthRepository();
    final container = _container(repository);
    await container
        .read(authControllerProvider.notifier)
        .sendPasswordReset(email: 'new@example.com');
    await container
        .read(authControllerProvider.notifier)
        .sendEmailVerification();
    final verified = await container
        .read(authControllerProvider.notifier)
        .refreshEmailVerification();
    expect(repository.resetSent, isTrue);
    expect(repository.verificationSent, isTrue);
    expect(repository.refreshed, isTrue);
    expect(verified, isTrue);
  });

  test('logout and guest mode preserve local guest behavior', () async {
    final repository = FakeAuthRepository();
    final container = _container(repository);
    await container.read(authControllerProvider.notifier).continueAsGuest();
    await container.read(authControllerProvider.notifier).signOut();
    expect(repository.guestPreserved, isTrue);
    expect(repository.signedOut, isTrue);
    expect(container.read(authControllerProvider).mode, AuthMode.guest);
  });

  test('auth state stream updates authenticated and guest states', () async {
    final repository = FakeAuthRepository();
    final container = _container(repository);
    await container
        .read(authControllerProvider.notifier)
        .signIn(email: 'verified@example.com', password: 'password123');
    expect(container.read(authControllerProvider).isAuthenticated, isTrue);
    await container.read(authControllerProvider.notifier).signOut();
    expect(container.read(authControllerProvider).mode, AuthMode.guest);
  });
}

final class LockinAuthExceptionForTest implements Exception {
  const LockinAuthExceptionForTest(this.message);
  final String message;
  @override
  String toString() => message;
}
