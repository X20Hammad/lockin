// Tracks the current local calendar date and refreshes after app lifecycle changes.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/calendar_date.dart';
import 'clock_provider.dart';

/// Provides today's date and refreshes it when the app resumes.
final todayProvider = NotifierProvider<TodayNotifier, CalendarDate>(
  TodayNotifier.new,
);

/// Lifecycle-aware holder for the current date from the injected clock.
class TodayNotifier extends Notifier<CalendarDate> with WidgetsBindingObserver {
  @override
  CalendarDate build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    return CalendarDate.today(ref.watch(clockProvider));
  }

  /// Refreshes today's value from the current clock.
  void refresh() => state = CalendarDate.today(ref.read(clockProvider));

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }
}
