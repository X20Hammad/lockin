// Provider-independent authentication state models.

import 'package:flutter/foundation.dart';

import 'lockin_user.dart';

/// Authentication mode used by the application.
enum AuthMode {
  /// The user is using the existing offline/local-first application.
  guest,

  /// The user is authenticated by a future account provider.
  authenticated,
}

/// Observable authentication status for UI and route guards.
@immutable
final class LockinAuthState {
  /// Creates authentication state.
  const LockinAuthState({
    required this.mode,
    this.user,
    this.isLoading = false,
    this.error,
  });

  /// Initial and persistent offline state.
  static const guest = LockinAuthState(mode: AuthMode.guest);

  /// Current mode.
  final AuthMode mode;

  /// Authenticated user, or null in guest mode.
  final LockinUser? user;

  /// Whether an authentication operation is in progress.
  final bool isLoading;

  /// A safe, user-facing authentication operation error.
  final String? error;

  /// Whether account functionality should be protected from guest access.
  bool get isAuthenticated => mode == AuthMode.authenticated && user != null;

  /// Creates an updated state snapshot.
  LockinAuthState copyWith({
    AuthMode? mode,
    LockinUser? user,
    bool clearUser = false,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return LockinAuthState(
      mode: mode ?? this.mode,
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
