// Route protection boundary for future account-only features.

import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../domain/auth_state.dart';

/// Centralized redirect policy for authentication-aware routes.
abstract final class AuthRouteGuard {
  /// Account-only route locations can be added here in a future module.
  static const protectedLocations = <String>{};

  /// Redirects protected routes to Login while keeping guest mode available.
  static String? redirect({
    required LockinAuthState auth,
    required GoRouterState state,
  }) {
    final location = state.uri.toString();
    if (!protectedLocations.contains(location)) return null;
    if (auth.isAuthenticated) return null;
    return '${RoutePaths.login}?redirect=${Uri.encodeComponent(location)}';
  }
}
