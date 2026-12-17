// Installed launchable app metadata used by Focus app selection.

import 'package:flutter/foundation.dart';

/// A launchable Android app available for Focus blocking.
@immutable
final class InstalledFocusApp {
  /// Creates an installed app record.
  const InstalledFocusApp({required this.packageName, required this.label});

  /// Android package identifier.
  final String packageName;

  /// User-visible launcher label.
  final String label;
}
