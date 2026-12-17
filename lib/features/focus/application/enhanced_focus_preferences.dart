// Persisted enhanced Focus setup and break timer preferences.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/shared_preferences_provider.dart';

final enhancedFocusPreferencesProvider = Provider<EnhancedFocusPreferences>((
  ref,
) {
  return EnhancedFocusPreferences(ref.watch(sharedPreferencesProvider));
});

final class EnhancedFocusPreferences {
  EnhancedFocusPreferences(this.preferences);

  final SharedPreferences preferences;

  static const _shortBreak = 'lockin_focus_short_break_minutes';
  static const _longBreak = 'lockin_focus_long_break_minutes';
  static const _longAfter = 'lockin_focus_long_break_after';
  static const _mode = 'lockin_focus_mode';
  static const _breakEndsAt = 'lockin_focus_break_ends_at';
  static const _breakTotal = 'lockin_focus_break_total_seconds';
  static const _breakPhase = 'lockin_focus_break_phase';
  static const _completedIntervals = 'lockin_focus_completed_intervals';

  int get shortBreakMinutes => preferences.getInt(_shortBreak) ?? 5;
  int get longBreakMinutes => preferences.getInt(_longBreak) ?? 15;
  int get longBreakAfter => preferences.getInt(_longAfter) ?? 4;
  String get mode => preferences.getString(_mode) ?? 'Deep work';

  Future<void> save({
    required int shortBreakMinutes,
    required int longBreakMinutes,
    required int longBreakAfter,
    required String mode,
  }) async {
    await preferences.setInt(_shortBreak, shortBreakMinutes);
    await preferences.setInt(_longBreak, longBreakMinutes);
    await preferences.setInt(_longAfter, longBreakAfter);
    await preferences.setString(_mode, mode);
  }

  Future<void> saveBreak({
    required int totalSeconds,
    required int endsAtEpochMillis,
  }) async {
    await preferences.setInt(_breakTotal, totalSeconds);
    await preferences.setInt(_breakEndsAt, endsAtEpochMillis);
  }

  Future<void> clearBreak() async {
    await preferences.remove(_breakTotal);
    await preferences.remove(_breakEndsAt);
  }

  int get breakTotalSeconds => preferences.getInt(_breakTotal) ?? 0;
  int get breakEndsAtEpochMillis => preferences.getInt(_breakEndsAt) ?? 0;

  String get breakPhase => preferences.getString(_breakPhase) ?? 'Focus';
  Future<void> saveBreakPhase(String phase) =>
      preferences.setString(_breakPhase, phase);

  int get completedIntervals => preferences.getInt(_completedIntervals) ?? 0;
  Future<void> incrementCompletedIntervals() =>
      preferences.setInt(_completedIntervals, completedIntervals + 1);
  Future<void> clearCompletedIntervals() =>
      preferences.remove(_completedIntervals);
}
