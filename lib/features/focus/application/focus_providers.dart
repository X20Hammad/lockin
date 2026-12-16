// Riverpod providers for focus persistence, active state, and recent history.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/focus_session.dart';
import 'focus_controller.dart';

/// Reactive active focus timer.
final activeFocusSessionProvider = StreamProvider<FocusSession?>(
  (ref) => ref.watch(focusRepositoryProvider).watchActive(),
);

/// Recent completed and cancelled sessions.
final focusHistoryProvider = StreamProvider<List<FocusSession>>(
  (ref) => ref.watch(focusRepositoryProvider).watchHistory(),
);

/// Durable timer lifecycle controller.
final focusControllerProvider =
    NotifierProvider<FocusController, FocusControllerState>(
      FocusController.new,
    );
