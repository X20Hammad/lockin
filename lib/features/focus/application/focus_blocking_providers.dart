// Providers for Android app-blocking state and launcher icons.

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/focus_blocking_platform.dart';
import '../domain/focus_blocking_status.dart';

/// Native Android PackageManager and accessibility-service bridge.
final focusBlockingPlatformProvider = Provider<FocusBlockingPlatform>(
  (ref) => const FocusBlockingPlatform(),
);

/// Current native accessibility consent, permission, and app selection state.
final focusBlockingStatusProvider = FutureProvider<FocusBlockingStatus>(
  (ref) => ref.watch(focusBlockingPlatformProvider).getStatus(),
);

/// Lazily loads one launcher icon and caches it while the provider is alive.
final focusBlockingAppIconProvider =
    FutureProvider.autoDispose.family<Uint8List?, String>(
      (ref, packageName) => ref
          .watch(focusBlockingPlatformProvider)
          .loadAppIcon(packageName),
    );
