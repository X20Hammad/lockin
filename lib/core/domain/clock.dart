// Clock interface for deterministic time-dependent domain and data behavior.

/// Supplies the current instant to application data and domain code.
abstract interface class Clock {
  /// Returns the current instant.
  DateTime now();
}

/// Clock backed by the system time source.
class SystemClock implements Clock {
  /// Creates a system clock.
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
