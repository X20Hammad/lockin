// Device and consent state for Android Focus app blocking.

import 'package:flutter/foundation.dart';

/// Current platform, consent, service, and selection state for app blocking.
@immutable
final class FocusBlockingStatus {
  /// Creates a blocking status snapshot.
  const FocusBlockingStatus({
    required this.supported,
    required this.accessibilityEnabled,
    required this.disclosureAccepted,
    required this.selectedPackages,
    required this.focusBlockingActive,
  });

  /// Whether this build is running on Android.
  final bool supported;

  /// Whether the user enabled Lockin's AccessibilityService in Android Settings.
  final bool accessibilityEnabled;

  /// Whether the user accepted Lockin's in-app accessibility disclosure.
  final bool disclosureAccepted;

  /// Selected installed package identifiers.
  final Set<String> selectedPackages;

  /// Whether the native service currently has an active unpaused timer snapshot.
  final bool focusBlockingActive;

  /// Unsupported-platform status used by iOS and other non-Android builds.
  static const unsupported = FocusBlockingStatus(
    supported: false,
    accessibilityEnabled: false,
    disclosureAccepted: false,
    selectedPackages: {},
    focusBlockingActive: false,
  );
}
