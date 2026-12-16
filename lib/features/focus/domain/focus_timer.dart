// Pure focus timer duration presets and validation.

/// Supported focus duration presets, in minutes.
const focusDurationPresets = <int>[15, 25, 30, 45, 60];

/// Converts and validates a custom focus duration in minutes.
int focusDurationSeconds(int minutes) {
  if (minutes < 1 || minutes > 240)
    throw RangeError.range(minutes, 1, 240, 'minutes');
  return minutes * 60;
}
