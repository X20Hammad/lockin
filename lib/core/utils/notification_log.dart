// Internal diagnostic logging for the local notification pipeline.

import 'package:flutter/foundation.dart';

/// Emits tagged log lines for notification diagnostics.
///
/// Lines are visible in logcat (`adb logcat | findstr lockin` on Windows) so
/// permission, scheduling, cancellation, and restoration problems can be
/// traced on a real device without attaching a debugger.
final class NotificationLog {
  NotificationLog._();

  static const _tag = 'lockin/notifications';

  /// Logs a successful pipeline step.
  static void info(String message) => debugPrint('$_tag: $message');

  /// Logs a degraded but recoverable condition.
  static void warn(String message) => debugPrint('$_tag: WARNING $message');

  /// Logs a failure that was caught and handled.
  static void error(String message) => debugPrint('$_tag: ERROR $message');
}
