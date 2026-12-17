// Local profile and personalization domain model.

import 'package:flutter/foundation.dart';

@immutable
final class LockinProfile {
  /// Creates a local user profile.
  const LockinProfile({
    this.displayName = '',
    this.username = '',
    this.bio = '',
    this.imagePath,
  });

  final String displayName;
  final String username;
  final String bio;
  final String? imagePath;

  LockinProfile copyWith({
    String? displayName,
    String? username,
    String? bio,
    String? imagePath,
    bool clearImage = false,
  }) {
    return LockinProfile(
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
    );
  }
}
