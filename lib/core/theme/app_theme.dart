// Explicit Light and Dark Quiet Ledger ThemeData configurations.

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'lockin_colors.dart';
import 'lockin_dimensions.dart';
import 'lockin_spacing.dart';
import 'lockin_typography.dart';

/// Builds the approved Quiet Ledger application themes.
abstract final class AppTheme {
  static ThemeData get lightTheme =>
      buildLockinTheme(Brightness.light, LockinColors.light);

  static ThemeData get darkTheme =>
      buildLockinTheme(Brightness.dark, LockinColors.dark);

  static ThemeData buildTheme(
    Brightness brightness,
    LockinColors colors,
  ) => buildLockinTheme(brightness, colors);
}

/// Creates an explicit M3 [ColorScheme] with no seeded tonal palette.
ColorScheme buildLockinColorScheme(
  Brightness brightness,
  LockinColors colors,
) {
  final isLight = brightness == Brightness.light;
  return ColorScheme(
    brightness: brightness,
    primary: colors.ink,
    onPrimary: colors.onPrimary,
    primaryContainer: colors.surfaceMuted,
    onPrimaryContainer: colors.ink,
    primaryFixed: colors.ink,
    primaryFixedDim: isLight ? const Color(0xFF53585C) : const Color(0xFFA6ABAF),
    onPrimaryFixed: colors.onPrimary,
    onPrimaryFixedVariant: colors.onPrimary,
    secondary: colors.inkSecondary,
    onSecondary: colors.onPrimary,
    secondaryContainer: colors.surfaceMuted,
    onSecondaryContainer: colors.ink,
    secondaryFixed: colors.surfaceMuted,
    secondaryFixedDim: colors.surfaceSelected,
    onSecondaryFixed: colors.ink,
    onSecondaryFixedVariant: colors.inkSecondary,
    tertiary: colors.info,
    onTertiary: colors.onInfo,
    tertiaryContainer: colors.infoTint,
    onTertiaryContainer: colors.info,
    tertiaryFixed: colors.infoTint,
    tertiaryFixedDim: colors.infoTint,
    onTertiaryFixed: colors.info,
    onTertiaryFixedVariant: colors.info,
    error: colors.danger,
    onError: colors.onDanger,
    errorContainer: colors.dangerTint,
    onErrorContainer: colors.danger,
    surface: colors.surface,
    onSurface: colors.ink,
    onSurfaceVariant: colors.inkSecondary,
    surfaceDim: isLight ? colors.surfaceMuted : colors.canvas,
    surfaceBright: colors.surfaceElevated,
    surfaceContainerLowest: isLight ? colors.surfaceElevated : colors.canvas,
    surfaceContainerLow: isLight ? colors.surface : colors.surface,
    surfaceContainer: isLight ? colors.canvas : colors.surface,
    surfaceContainerHigh: colors.surfaceMuted,
    surfaceContainerHighest: isLight
        ? colors.surfaceSelected
        : colors.surfaceElevated,
    outline: colors.borderInteractive,
    outlineVariant: colors.border,
    surfaceTint: const Color(0x00000000),
    shadow: const Color(0xFF000000),
    scrim: colors.scrim,
    inverseSurface: colors.surfaceInverse,
    onInverseSurface: colors.onSurfaceInverse,
    inversePrimary: isLight ? const Color(0xFFF1F1ED) : const Color(0xFF151719),
  );
}

/// Builds a complete Quiet Ledger [ThemeData].
ThemeData buildLockinTheme(Brightness brightness, LockinColors colors) {
  final scheme = buildLockinColorScheme(brightness, colors);
  final typography = LockinTypography.standard;
  final textTheme = buildLockinTextTheme(typography);
  const transparent = Color(0x00000000);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    textTheme: textTheme,
    extensions: <ThemeExtension<dynamic>>[colors, typography],
    scaffoldBackgroundColor: colors.canvas,
    canvasColor: colors.canvas,
    primaryColor: colors.ink,
    dividerColor: colors.border,
    splashColor: transparent,
    highlightColor: transparent,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      backgroundColor: colors.canvas,
      foregroundColor: colors.ink,
      surfaceTintColor: transparent,
      shadowColor: transparent,
      titleTextStyle: typography.titleM,
      toolbarHeight: LockinDimensions.appBarHeight,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: colors.canvas,
        statusBarIconBrightness:
            brightness == Brightness.dark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: colors.navBackground,
        systemNavigationBarDividerColor: colors.navBorder,
        systemNavigationBarIconBrightness:
            brightness == Brightness.dark ? Brightness.light : Brightness.dark,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surface,
      surfaceTintColor: transparent,
      shadowColor: transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colors.border),
      ),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
    ),
    dividerTheme: DividerThemeData(
      color: colors.border,
      thickness: LockinSpacing.hairline,
      space: LockinSpacing.hairline,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceElevated,
      surfaceTintColor: transparent,
      elevation: 0,
      barrierColor: colors.scrim,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.border),
      ),
      titleTextStyle: typography.titleL,
      contentTextStyle: typography.bodyM,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceElevated,
      modalBackgroundColor: colors.surfaceElevated,
      modalBarrierColor: colors.scrim,
      surfaceTintColor: transparent,
      elevation: 0,
      modalElevation: 0,
      dragHandleColor: colors.borderStrong,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.surfaceInverse,
      contentTextStyle: typography.bodyM.copyWith(
        color: colors.onSurfaceInverse,
      ),
      actionTextColor: colors.onSurfaceInverse,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(
          Size(48, LockinDimensions.minButtonHeight),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.disabledSurface;
          return colors.ink;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.inkDisabled;
          return colors.onPrimary;
        }),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) return colors.onPrimary.withValues(alpha: 0.102);
          if (states.contains(WidgetState.hovered)) return colors.onPrimary.withValues(alpha: 0.0588);
          return transparent;
        }),
        elevation: const WidgetStatePropertyAll<double>(0),
        padding: const WidgetStatePropertyAll<EdgeInsets>(
          EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        textStyle: WidgetStatePropertyAll<TextStyle>(typography.labelL),
        animationDuration: const Duration(milliseconds: 180),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, LockinDimensions.minButtonHeight),
        foregroundColor: colors.ink,
        disabledForegroundColor: colors.inkDisabled,
        overlayColor: colors.stateHover,
        elevation: 0,
        side: BorderSide(color: colors.borderInteractive),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: typography.labelL,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, LockinDimensions.minButtonHeight),
        foregroundColor: colors.ink,
        disabledForegroundColor: colors.inkDisabled,
        overlayColor: colors.stateHover,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: typography.labelL,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: colors.ink,
        disabledForegroundColor: colors.inkDisabled,
        overlayColor: colors.stateHover,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 0,
      highlightElevation: 0,
      backgroundColor: colors.ink,
      foregroundColor: colors.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(48, LockinDimensions.segmentedHeight),
        backgroundColor: colors.surface,
        foregroundColor: colors.ink,
        selectedBackgroundColor: colors.ink,
        selectedForegroundColor: colors.onPrimary,
        disabledBackgroundColor: colors.disabledSurface,
        disabledForegroundColor: colors.inkDisabled,
        side: BorderSide(color: colors.borderInteractive),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: typography.labelM,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surface,
      selectedColor: colors.ink,
      disabledColor: colors.disabledSurface,
      labelStyle: typography.labelM,
      secondaryLabelStyle: typography.labelM,
      side: BorderSide(color: colors.borderInteractive),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(horizontal: 12),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.inputBackground,
      hintStyle: typography.bodyL.copyWith(color: colors.inputPlaceholder),
      labelStyle: typography.bodyS.copyWith(color: colors.inkSecondary),
      helperStyle: typography.bodyS.copyWith(color: colors.inkSecondary),
      errorStyle: typography.bodyS.copyWith(color: colors.danger),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colors.inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colors.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colors.inputBorderFocus, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colors.inputBorderError),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colors.inputBorderError, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colors.borderDisabled),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return colors.disabledSurface;
        if (states.contains(WidgetState.selected)) return colors.ink;
        return transparent;
      }),
      checkColor: WidgetStatePropertyAll<Color>(colors.onPrimary),
      overlayColor: WidgetStatePropertyAll<Color>(colors.stateHover),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      side: BorderSide(color: colors.borderInteractive, width: 1.5),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.onPrimary;
        return colors.ink;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.ink;
        return colors.surfaceMuted;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.ink;
        return colors.borderInteractive;
      }),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.progressFill,
      linearTrackColor: colors.progressTrack,
      circularTrackColor: colors.border,
      refreshBackgroundColor: colors.surface,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: LockinDimensions.bottomNavigationMinHeight,
      backgroundColor: colors.navBackground,
      elevation: 0,
      surfaceTintColor: transparent,
      indicatorColor: transparent,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return typography.labelM.copyWith(
          color: selected
              ? colors.navSelectedForeground
              : colors.navUnselectedForeground,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: LockinDimensions.iconNavigation,
          color: selected
              ? colors.navSelectedForeground
              : colors.navUnselectedForeground,
        );
      }),
    ),
  );
}
