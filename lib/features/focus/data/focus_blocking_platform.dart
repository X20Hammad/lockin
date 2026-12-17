// MethodChannel API for Android app discovery and native focus blocking.

import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/focus_blocking_status.dart';
import '../domain/installed_focus_app.dart';

/// Talks to the Android PackageManager and Lockin accessibility service.
final class FocusBlockingPlatform {
  /// Creates the platform bridge.
  const FocusBlockingPlatform();

  static const _channel = MethodChannel('lockin/focus_blocking');

  /// Returns true only where the native Android blocker is implemented.
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Loads consent, service, selection, and native timer state.
  Future<FocusBlockingStatus> getStatus() async {
    if (!isSupported) return FocusBlockingStatus.unsupported;
    final result = await _channel.invokeMapMethod<String, Object?>('getStatus');
    if (result == null) {
      throw const FormatException('Android returned no app-blocking status.');
    }

    final selected = result['selectedPackages'];
    if (selected is! List<Object?>) {
      throw const FormatException('Android returned an invalid app selection.');
    }

    return FocusBlockingStatus(
      supported: result['supported'] == true,
      accessibilityEnabled: result['accessibilityEnabled'] == true,
      disclosureAccepted: result['disclosureAccepted'] == true,
      selectedPackages: selected.whereType<String>().toSet(),
      focusBlockingActive: result['focusBlockingActive'] == true,
    );
  }

  /// Lists installed launcher apps after native safety exclusions.
  Future<List<InstalledFocusApp>> listLaunchableApps() async {
    if (!isSupported) return const [];
    final result = await _channel.invokeMethod<Object?>('listLaunchableApps');
    if (result is! List<Object?>) {
      throw const FormatException('Android returned an invalid app list.');
    }

    final apps = <InstalledFocusApp>[];
    for (final item in result) {
      if (item is! Map<Object?, Object?>) continue;
      final packageName = item['packageName'];
      final label = item['label'];
      if (packageName is String && label is String) {
        apps.add(InstalledFocusApp(packageName: packageName, label: label));
      }
    }
    return apps;
  }

  /// Loads one launcher icon as PNG bytes, or null if the package disappeared.
  Future<Uint8List?> loadAppIcon(String packageName) async {
    if (!isSupported) return null;
    final icon = await _channel.invokeMethod<Uint8List>(
      'loadAppIcon',
      {'packageName': packageName},
    );
    return icon;
  }

  /// Persists the selected packages in native SharedPreferences.
  Future<void> saveSelectedPackages(Set<String> packageNames) async {
    if (!isSupported) return;
    await _channel.invokeMethod<void>(
      'saveSelectedPackages',
      {'packageNames': packageNames.toList(growable: false)},
    );
  }

  /// Synchronizes the durable Focus session snapshot used by the service.
  Future<void> setFocusSession({
    required bool active,
    required String? sessionId,
    required int? endsAtEpochMillis,
  }) async {
    if (!isSupported) return;
    await _channel.invokeMethod<void>('setFocusSession', {
      'active': active,
      'sessionId': sessionId,
      'endsAtEpochMillis': endsAtEpochMillis,
    });
  }

  /// Stores the user's affirmative accessibility disclosure decision.
  Future<void> setDisclosureAccepted(bool accepted) async {
    if (!isSupported) return;
    await _channel.invokeMethod<void>(
      'setDisclosureAccepted',
      {'accepted': accepted},
    );
  }

  /// Opens Android's user-controlled Accessibility settings.
  Future<void> openAccessibilitySettings() async {
    if (!isSupported) return;
    await _channel.invokeMethod<void>('openAccessibilitySettings');
  }

  /// Reads an early-end request created from the native blocking overlay.
  Future<String?> pendingEarlyEndSessionId() async {
    if (!isSupported) return null;
    return _channel.invokeMethod<String?>('pendingEarlyEndSessionId');
  }

  /// Clears a native end request after Drift has persisted its result.
  Future<void> clearPendingEarlyEnd(String sessionId) async {
    if (!isSupported) return;
    await _channel.invokeMethod<void>(
      'clearPendingEarlyEnd',
      {'sessionId': sessionId},
    );
  }
}
