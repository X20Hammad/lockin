// Authentication-ready user and profile domain models.

import 'package:flutter/foundation.dart';

/// A provider-independent representation of an authenticated Lockin user.
@immutable
final class LockinUser {
  /// Creates a Lockin user record.
  const LockinUser({
    required this.id,
    required this.email,
    this.displayName,
    this.emailVerified = false,
  });

  /// Stable account identifier supplied by the future authentication provider.
  final String id;

  /// User email address.
  final String email;

  /// Optional display name, synchronized from the future profile repository.
  final String? displayName;

  /// Whether Firebase has verified this email address.
  final bool emailVerified;
}

/// Account profile data kept separate from authentication credentials.
@immutable
final class LockinProfile {
  /// Creates a Lockin profile.
  const LockinProfile({
    required this.userId,
    required this.email,
    this.displayName,
  });

  /// Identifier associated with [LockinUser].
  final String userId;

  /// Account email.
  final String email;

  /// Future editable profile name.
  final String? displayName;
}
