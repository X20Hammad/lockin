// Responsive window classes and Quiet Ledger content-width helpers.

import 'package:material_ui/material_ui.dart';

/// Supported responsive window classes.
enum LockinWindowClass { compact, medium, expanded }

/// Pure responsive layout helpers for Quiet Ledger screens.
abstract final class LockinLayout {
  static const double compactBreakpoint = 600;
  static const double expandedBreakpoint = 1024;
  static const double readingMaxWidth = 720;
  static const double dataMaxWidth = 960;
  static const double formMaxWidth = 560;
  static const double authMaxWidth = 400;
  static const double dialogMaxWidth = 480;
  static const double bottomSheetMaxWidth = 640;
  static const double bottomNavigationMaxWidth = 720;

  static LockinWindowClass windowClassForWidth(double width) {
    if (width < compactBreakpoint) return LockinWindowClass.compact;
    if (width < expandedBreakpoint) return LockinWindowClass.medium;
    return LockinWindowClass.expanded;
  }

  static LockinLayoutValues of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return LockinLayoutValues.forWidth(width);
  }
}

/// Resolved page margin and content width values for one window width.
@immutable
class LockinLayoutValues {
  const LockinLayoutValues({
    required this.windowClass,
    required this.pageMargin,
  });

  factory LockinLayoutValues.forWidth(double width) {
    final windowClass = LockinLayout.windowClassForWidth(width);
    final pageMargin = switch (windowClass) {
      LockinWindowClass.compact => 20.0,
      LockinWindowClass.medium => 24.0,
      LockinWindowClass.expanded => 32.0,
    };
    return LockinLayoutValues(
      windowClass: windowClass,
      pageMargin: pageMargin,
    );
  }

  final LockinWindowClass windowClass;
  final double pageMargin;

  double readingWidth(double viewportWidth) =>
      viewportWidth.clamp(0, LockinLayout.readingMaxWidth).toDouble();

  double dataWidth(double viewportWidth) =>
      viewportWidth.clamp(0, LockinLayout.dataMaxWidth).toDouble();

  double formWidth(double viewportWidth) =>
      viewportWidth.clamp(0, LockinLayout.formMaxWidth).toDouble();

  double authWidth(double viewportWidth) =>
      viewportWidth.clamp(0, LockinLayout.authMaxWidth).toDouble();
}
