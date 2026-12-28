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

  static ThemeData buildTheme(Brightness brightness, LockinColors colors) =>
      buildLockinTheme(brightness, colors);
}

/// Creates an explicit M3 [ColorScheme] with no seeded tonal palette.
ColorScheme buildLockinColorScheme(Brightness brightness, LockinColors colors) {
  final isLight = brightness == Brightness.light;
  return ColorScheme(
    brightness: brightness,
    primary: colors.ink,
    onPrimary: colors.onPrimary,
    primaryContainer: colors.surfaceMuted,
    onPrimaryContainer: colors.ink,
    primaryFixed: colors.ink,
    primaryFixedDim: isLight
        ? const Color(0xFF53585C)
        : const Color(0xFFA6ABAF),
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
  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  );
  final inputDecorationTheme = InputDecorationTheme(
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
  );
  final dialogButtonStyle = TextButton.styleFrom(
    minimumSize: const Size(48, LockinDimensions.minButtonHeight),
    foregroundColor: colors.ink,
    disabledForegroundColor: colors.inkDisabled,
    overlayColor: colors.stateHover,
    elevation: 0,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    shape: controlShape,
    textStyle: typography.labelL,
  );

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
        statusBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarColor: colors.navBackground,
        systemNavigationBarDividerColor: colors.navBorder,
        systemNavigationBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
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
      shape: controlShape.copyWith(side: BorderSide(color: colors.border)),
      titleTextStyle: typography.titleL.copyWith(color: colors.ink),
      contentTextStyle: typography.bodyM.copyWith(color: colors.inkSecondary),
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(
          Size(48, LockinDimensions.minButtonHeight),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.disabledSurface;
          }
          return colors.ink;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.inkDisabled;
          }
          return colors.onPrimary;
        }),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return colors.onPrimary.withValues(alpha: 0.102);
          }
          if (states.contains(WidgetState.hovered)) {
            return colors.onPrimary.withValues(alpha: 0.0588);
          }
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
        disabledForegroundColor: colors.inkSecondary,
        side: BorderSide(color: colors.borderInteractive),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: typography.labelM,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surface,
      selectedColor: colors.ink,
      disabledColor: colors.disabledSurface,
      showCheckmark: false,
      labelStyle: typography.labelM.copyWith(
        color: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.inkSecondary;
          }
          if (states.contains(WidgetState.selected)) {
            return colors.onPrimary;
          }
          return colors.ink;
        }),
      ),
      secondaryLabelStyle: typography.labelM.copyWith(
        color: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.inkSecondary;
          }
          if (states.contains(WidgetState.selected)) {
            return colors.onPrimary;
          }
          return colors.ink;
        }),
      ),
      side: BorderSide(color: colors.borderInteractive),
      shape: controlShape,
      padding: const EdgeInsets.symmetric(horizontal: 12),
    ),
    inputDecorationTheme: inputDecorationTheme,
    datePickerTheme: DatePickerThemeData(
      backgroundColor: colors.surfaceElevated,
      surfaceTintColor: transparent,
      elevation: 0,
      shadowColor: transparent,
      shape: controlShape.copyWith(side: BorderSide(color: colors.border)),
      dayShape: WidgetStatePropertyAll<OutlinedBorder?>(controlShape),
      headerBackgroundColor: colors.surfaceElevated,
      headerForegroundColor: colors.ink,
      headerHeadlineStyle: typography.titleL.copyWith(color: colors.ink),
      headerHelpStyle: typography.bodyS.copyWith(color: colors.inkSecondary),
      weekdayStyle: typography.bodyS.copyWith(color: colors.inkSecondary),
      dayStyle: typography.bodyM.copyWith(color: colors.ink),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return colors.inkDisabled;
        if (states.contains(WidgetState.selected)) return colors.onPrimary;
        return colors.ink;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.ink;
        return transparent;
      }),
      dayOverlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.onPrimary.withValues(alpha: 0.12);
        }
        return colors.stateHover;
      }),
      todayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return colors.inkDisabled;
        if (states.contains(WidgetState.selected)) return colors.onPrimary;
        return colors.ink;
      }),
      todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.ink;
        return transparent;
      }),
      todayBorder: BorderSide(color: colors.ink),
      yearStyle: typography.bodyM.copyWith(color: colors.ink),
      yearForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return colors.inkDisabled;
        if (states.contains(WidgetState.selected)) return colors.onPrimary;
        return colors.ink;
      }),
      yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.ink;
        return transparent;
      }),
      yearOverlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.onPrimary.withValues(alpha: 0.12);
        }
        return colors.stateHover;
      }),
      dividerColor: colors.border,
      cancelButtonStyle: dialogButtonStyle,
      confirmButtonStyle: dialogButtonStyle,
      toggleButtonTextStyle: typography.labelM.copyWith(color: colors.ink),
      subHeaderForegroundColor: colors.inkSecondary,
      rangeSelectionBackgroundColor: colors.surfaceSelected,
      rangeSelectionOverlayColor: WidgetStatePropertyAll<Color?>(
        colors.stateHover,
      ),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: colors.surfaceElevated,
      elevation: 0,
      shape: controlShape.copyWith(side: BorderSide(color: colors.border)),
      helpTextStyle: typography.bodyS.copyWith(color: colors.inkSecondary),
      hourMinuteColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected))
          return colors.surfaceSelected;
        return colors.surfaceMuted;
      }),
      hourMinuteTextColor: WidgetStateColor.resolveWith((_) => colors.ink),
      hourMinuteTextStyle: typography.displayM.copyWith(color: colors.ink),
      hourMinuteShape: controlShape,
      dialBackgroundColor: colors.surfaceMuted,
      dialHandColor: colors.ink,
      dialTextColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.onPrimary;
        return colors.ink;
      }),
      dialTextStyle: typography.bodyL.copyWith(color: colors.ink),
      entryModeIconColor: colors.ink,
      dayPeriodColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.ink;
        return colors.surfaceMuted;
      }),
      dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.onPrimary;
        return colors.ink;
      }),
      dayPeriodTextStyle: typography.labelM.copyWith(color: colors.ink),
      dayPeriodBorderSide: BorderSide(color: colors.borderInteractive),
      dayPeriodShape: controlShape,
      timeSelectorSeparatorColor: WidgetStatePropertyAll<Color?>(
        colors.inkSecondary,
      ),
      timeSelectorSeparatorTextStyle: WidgetStatePropertyAll<TextStyle?>(
        typography.labelL.copyWith(color: colors.inkSecondary),
      ),
      cancelButtonStyle: dialogButtonStyle,
      confirmButtonStyle: dialogButtonStyle,
      inputDecorationTheme: inputDecorationTheme,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.surfaceElevated,
      surfaceTintColor: transparent,
      elevation: 0,
      shadowColor: transparent,
      shape: controlShape.copyWith(side: BorderSide(color: colors.border)),
      textStyle: typography.bodyM.copyWith(color: colors.ink),
      labelTextStyle: WidgetStatePropertyAll<TextStyle?>(
        typography.bodyM.copyWith(color: colors.ink),
      ),
      iconColor: colors.ink,
      iconSize: LockinDimensions.iconNavigation,
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll<Color?>(colors.surfaceElevated),
        surfaceTintColor: const WidgetStatePropertyAll<Color?>(transparent),
        elevation: const WidgetStatePropertyAll<double?>(0),
        shadowColor: const WidgetStatePropertyAll<Color?>(transparent),
        shape: WidgetStatePropertyAll<OutlinedBorder>(
          controlShape.copyWith(side: BorderSide(color: colors.border)),
        ),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: typography.bodyM.copyWith(color: colors.ink),
      inputDecorationTheme: inputDecorationTheme,
      disabledColor: colors.inkDisabled,
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll<Color?>(colors.surfaceElevated),
        surfaceTintColor: const WidgetStatePropertyAll<Color?>(transparent),
        elevation: const WidgetStatePropertyAll<double?>(0),
        shadowColor: const WidgetStatePropertyAll<Color?>(transparent),
        shape: WidgetStatePropertyAll<OutlinedBorder>(
          controlShape.copyWith(side: BorderSide(color: colors.border)),
        ),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: colors.ink,
      inactiveTrackColor: colors.border,
      thumbColor: colors.ink,
      overlayColor: colors.stateHover,
      valueIndicatorColor: colors.surfaceInverse,
      valueIndicatorTextStyle: typography.bodyS.copyWith(
        color: colors.onSurfaceInverse,
      ),
      activeTickMarkColor: colors.onPrimary,
      inactiveTickMarkColor: colors.inkSecondary,
      disabledActiveTrackColor: colors.inkDisabled,
      disabledInactiveTrackColor: colors.borderDisabled,
      disabledActiveTickMarkColor: colors.disabledSurface,
      disabledInactiveTickMarkColor: colors.inkDisabled,
      disabledThumbColor: colors.inkDisabled,
      showValueIndicator: ShowValueIndicator.never,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colors.surfaceInverse,
        borderRadius: BorderRadius.circular(4),
      ),
      textStyle: typography.bodyS.copyWith(color: colors.onSurfaceInverse),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.disabledSurface;
        }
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
