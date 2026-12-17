// Mock-state tests for mobile authentication route protection.

import 'package:flutter_test/flutter_test.dart';
import 'package:lockin/core/router/route_names.dart';
import 'package:lockin/features/auth/application/auth_route_guard.dart';
import 'package:lockin/features/auth/domain/auth_state.dart';
import 'package:lockin/features/auth/domain/lockin_user.dart';

void main() {
  test('guest is directed to login on verification route', () {
    const auth = LockinAuthState.guest;
    expect(auth.isAuthenticated, isFalse);
    expect(AuthRouteGuard.verificationRedirect(auth: auth), RoutePaths.login);
  });

  test('unverified account is directed away from verified-account route', () {
    const auth = LockinAuthState(
      mode: AuthMode.authenticated,
      user: LockinUser(
        id: 'firebase-1',
        email: 'pending@example.com',
        emailVerified: false,
      ),
    );
    expect(AuthRouteGuard.verificationRedirect(auth: auth), isNull);
  });

  test('verified account cannot remain on verification route', () {
    const auth = LockinAuthState(
      mode: AuthMode.authenticated,
      user: LockinUser(
        id: 'firebase-1',
        email: 'verified@example.com',
        emailVerified: true,
      ),
    );
    expect(AuthRouteGuard.verificationRedirect(auth: auth), RoutePaths.today);
  });
}
