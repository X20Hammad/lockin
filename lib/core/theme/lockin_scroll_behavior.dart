// App-wide Quiet Ledger scroll behavior without overscroll stretch or glow.

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Clamped scrolling with no overscroll indicator on every platform.
class LockinScrollBehavior extends MaterialScrollBehavior {
  /// Creates the Lockin scroll behavior.
  const LockinScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.unknown,
  };
}
