// Central color definitions for both light and dark themes.

import 'package:material_ui/material_ui.dart';

/// Central repository of palette colors used to construct application themes.
abstract final class AppColors {
  /// Electric blue foundation for the Lockin command-center palette.
  static const Color primarySeed = Color(0xFF287BFF);

  // Icy light surfaces keep the blue accents crisp and readable.
  static const Color lightPrimary = Color(0xFF1769D2);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFDCEBFF);
  static const Color lightOnPrimaryContainer = Color(0xFF082A5B);
  static const Color lightSecondary = Color(0xFF087E96);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightTertiary = Color(0xFF087E96);
  static const Color lightBackground = Color(0xFFF1F6FC);
  static const Color lightOnBackground = Color(0xFF13263A);
  static const Color lightSurface = Color(0xFFFAFCFF);
  static const Color lightOnSurface = Color(0xFF13263A);
  static const Color lightSurfaceContainer = Color(0xFFE8F0F9);
  static const Color lightSurfaceContainerHigh = Color(0xFFDFEAF5);
  static const Color lightSurfaceContainerHighest = Color(0xFFD5E3F1);
  static const Color lightOnSurfaceVariant = Color(0xFF526B84);
  static const Color lightOutline = Color(0xFFB8C9DB);
  static const Color lightOutlineVariant = Color(0xFFD4E0EC);

  // Midnight navy and deep blue surfaces are the default dark identity.
  static const Color darkPrimary = Color(0xFF55A0FF);
  static const Color darkOnPrimary = Color(0xFF061A32);
  static const Color darkPrimaryContainer = Color(0xFF143B68);
  static const Color darkOnPrimaryContainer = Color(0xFFD9EAFF);
  static const Color darkSecondary = Color(0xFF47D5E8);
  static const Color darkOnSecondary = Color(0xFF052630);
  static const Color darkTertiary = Color(0xFF47D5E8);
  static const Color darkBackground = Color(0xFF071321);
  static const Color darkOnBackground = Color(0xFFF1F7FF);
  static const Color darkSurface = Color(0xFF0B1B2C);
  static const Color darkOnSurface = Color(0xFFF1F7FF);
  static const Color darkSurfaceContainer = Color(0xFF10243A);
  static const Color darkSurfaceContainerHigh = Color(0xFF18314B);
  static const Color darkSurfaceContainerHighest = Color(0xFF203B55);
  static const Color darkOnSurfaceVariant = Color(0xFFA5BCD2);
  static const Color darkOutline = Color(0xFF49627D);
  static const Color darkOutlineVariant = Color(0xFF263E57);

  /// Bright cyan used for selective progress accents and highlights.
  static const Color cyan = Color(0xFF29DDF2);

  /// Muted blue used for low-emphasis borders and surfaces.
  static const Color blueGlow = Color(0xFF287BFF);

  /// Dark surface tint used for restrained highlight gradients.
  static const Color darkSurfaceHighlight = Color(0xFF153451);

  /// Light surface tint used for restrained highlight gradients.
  static const Color lightSurfaceHighlight = Color(0xFFF4F9FF);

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
