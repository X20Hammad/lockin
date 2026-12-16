// Central color definitions for both light and dark themes.

import 'package:material_ui/material_ui.dart';

/// Central repository of palette colors used to construct application themes.
abstract final class AppColors {
  /// Focused, disciplined indigo seed color representing determination.
  static const Color primarySeed = Color(0xFF5B4BDB);

  // Light Mode Palette
  static const Color lightPrimary = Color(0xFF5B4BDB);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFE4E1FF);
  static const Color lightOnPrimaryContainer = Color(0xFF170065);

  static const Color lightBackground = Color(0xFFF7F8FA);
  static const Color lightOnBackground = Color(0xFF15151B);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightOnSurface = Color(0xFF15151B);
  static const Color lightSurfaceContainer = Color(0xFFEFF1F5);
  static const Color lightSurfaceContainerHigh = Color(0xFFE6E9EF);
  static const Color lightOnSurfaceVariant = Color(0xFF5B5D6E);
  static const Color lightOutline = Color(0xFFD3D6E2);
  static const Color lightOutlineVariant = Color(0xFFE3E5EE);

  // Dark Mode Palette
  static const Color darkPrimary = Color(0xFF8E81FF);
  static const Color darkOnPrimary = Color(0xFF190069);
  static const Color darkPrimaryContainer = Color(0xFF4332C3);
  static const Color darkOnPrimaryContainer = Color(0xFFE4E1FF);

  static const Color darkBackground = Color(0xFF0F0F14);
  static const Color darkOnBackground = Color(0xFFEDEDF2);
  static const Color darkSurface = Color(0xFF171720);
  static const Color darkOnSurface = Color(0xFFEDEDF2);
  static const Color darkSurfaceContainer = Color(0xFF20202C);
  static const Color darkSurfaceContainerHigh = Color(0xFF292938);
  static const Color darkOnSurfaceVariant = Color(0xFFA1A3B5);
  static const Color darkOutline = Color(0xFF3B3B4E);
  static const Color darkOutlineVariant = Color(0xFF2D2D3D);

  /// Accessible preset category colors, selected by users when editing categories.
  static const List<Color> categoryPalette = [
    Color(0xFF5B4BDB),
    Color(0xFF006D77),
    Color(0xFFB45309),
    Color(0xFFB4235A),
    Color(0xFF287D3C),
    Color(0xFF2366A8),
    Color(0xFF7952A8),
    Color(0xFF9A6700),
    Color(0xFFB54708),
    Color(0xFF4B5563),
  ];

  /// Priority colors used with text and icons, never as the only status cue.
  static const Color priorityLow = Color(0xFF287D3C);

  /// Medium priority color.
  static const Color priorityMedium = Color(0xFFB45309);

  /// High priority color.
  static const Color priorityHigh = Color(0xFFB42318);
  /// Low priority accent with contrast on dark surfaces.
  static const Color darkPriorityLow = Color(0xFF73D695);
  /// Medium priority accent with contrast on dark surfaces.
  static const Color darkPriorityMedium = Color(0xFFFFC477);
  /// High priority accent with contrast on dark surfaces.
  static const Color darkPriorityHigh = Color(0xFFFF8A80);
}
