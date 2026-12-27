// Semantic Quiet Ledger colour tokens for light and dark themes.

import 'package:material_ui/material_ui.dart';

/// Immutable semantic colour palette for the Quiet Ledger design system.
@immutable
class LockinColors extends ThemeExtension<LockinColors> {
  const LockinColors({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.surfaceSelected,
    required this.surfaceInverse,
    required this.onSurfaceInverse,
    required this.scrim,
    required this.ink,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.inkDisabled,
    required this.onPrimary,
    required this.focusRing,
    required this.focusRingOnInverse,
    required this.border,
    required this.borderStrong,
    required this.borderInteractive,
    required this.borderDisabled,
    required this.stateHover,
    required this.statePressed,
    required this.stateDragged,
    required this.disabledSurface,
    required this.inputBackground,
    required this.inputBackgroundDisabled,
    required this.inputBorder,
    required this.inputBorderFocus,
    required this.inputBorderError,
    required this.inputPlaceholder,
    required this.navBackground,
    required this.navBorder,
    required this.navSelectedForeground,
    required this.navUnselectedForeground,
    required this.navIndicator,
    required this.navHoverOverlay,
    required this.navPressedOverlay,
    required this.success,
    required this.onSuccess,
    required this.successTint,
    required this.warning,
    required this.onWarning,
    required this.warningTint,
    required this.danger,
    required this.onDanger,
    required this.dangerTint,
    required this.info,
    required this.onInfo,
    required this.infoTint,
    required this.chartPrimary,
    required this.chartSecondary,
    required this.chartGrid,
    required this.chartAxis,
    required this.chartTrack,
    required this.chartPositive,
    required this.chartNegative,
    required this.chartWarning,
    required this.chartInfo,
    required this.progressTrack,
    required this.progressFill,
    required this.progressComplete,
    required this.dataViz,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color surfaceSelected;
  final Color surfaceInverse;
  final Color onSurfaceInverse;
  final Color scrim;
  final Color ink;
  final Color inkSecondary;
  final Color inkTertiary;
  final Color inkDisabled;
  final Color onPrimary;
  final Color focusRing;
  final Color focusRingOnInverse;
  final Color border;
  final Color borderStrong;
  final Color borderInteractive;
  final Color borderDisabled;
  final Color stateHover;
  final Color statePressed;
  final Color stateDragged;
  final Color disabledSurface;
  final Color inputBackground;
  final Color inputBackgroundDisabled;
  final Color inputBorder;
  final Color inputBorderFocus;
  final Color inputBorderError;
  final Color inputPlaceholder;
  final Color navBackground;
  final Color navBorder;
  final Color navSelectedForeground;
  final Color navUnselectedForeground;
  final Color navIndicator;
  final Color navHoverOverlay;
  final Color navPressedOverlay;
  final Color success;
  final Color onSuccess;
  final Color successTint;
  final Color warning;
  final Color onWarning;
  final Color warningTint;
  final Color danger;
  final Color onDanger;
  final Color dangerTint;
  final Color info;
  final Color onInfo;
  final Color infoTint;
  final Color chartPrimary;
  final Color chartSecondary;
  final Color chartGrid;
  final Color chartAxis;
  final Color chartTrack;
  final Color chartPositive;
  final Color chartNegative;
  final Color chartWarning;
  final Color chartInfo;
  final Color progressTrack;
  final Color progressFill;
  final Color progressComplete;
  final List<Color> dataViz;

  static const LockinColors light = LockinColors(
    canvas: Color(0xFFF6F6F3),
    surface: Color(0xFFFCFCFA),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEDEDE8),
    surfaceSelected: Color(0xFFE5E5E0),
    surfaceInverse: Color(0xFF16181A),
    onSurfaceInverse: Color(0xFFF6F6F3),
    scrim: Color(0x66000000),
    ink: Color(0xFF151719),
    inkSecondary: Color(0xFF53585C),
    inkTertiary: Color(0xFF62676B),
    inkDisabled: Color(0xFF858B90),
    onPrimary: Color(0xFFF6F6F3),
    focusRing: Color(0xFF151719),
    focusRingOnInverse: Color(0xFFF6F6F3),
    border: Color(0xFFDEDED8),
    borderStrong: Color(0xFFC4C5BE),
    borderInteractive: Color(0xFF7C817B),
    borderDisabled: Color(0xFFC4C5BE),
    stateHover: Color(0x0F151719),
    statePressed: Color(0x1A151719),
    stateDragged: Color(0x24151719),
    disabledSurface: Color(0xFFD9DAD4),
    inputBackground: Color(0xFFFCFCFA),
    inputBackgroundDisabled: Color(0xFFEDEDE8),
    inputBorder: Color(0xFF7C817B),
    inputBorderFocus: Color(0xFF151719),
    inputBorderError: Color(0xFFB3261E),
    inputPlaceholder: Color(0xFF53585C),
    navBackground: Color(0xFFF6F6F3),
    navBorder: Color(0xFFDEDED8),
    navSelectedForeground: Color(0xFF151719),
    navUnselectedForeground: Color(0xFF53585C),
    navIndicator: Color(0xFF151719),
    navHoverOverlay: Color(0x0F151719),
    navPressedOverlay: Color(0x1A151719),
    success: Color(0xFF1B7446),
    onSuccess: Color(0xFFFFFFFF),
    successTint: Color(0xFFE6F4EC),
    warning: Color(0xFF8A5A00),
    onWarning: Color(0xFFFFFFFF),
    warningTint: Color(0xFFF7EFE0),
    danger: Color(0xFFB3261E),
    onDanger: Color(0xFFFFFFFF),
    dangerTint: Color(0xFFFBE9E7),
    info: Color(0xFF1B5FA8),
    onInfo: Color(0xFFFFFFFF),
    infoTint: Color(0xFFE7F0FA),
    chartPrimary: Color(0xFF151719),
    chartSecondary: Color(0xFF8B8F88),
    chartGrid: Color(0xFFDEDED8),
    chartAxis: Color(0xFFC4C5BE),
    chartTrack: Color(0xFFEDEDE8),
    chartPositive: Color(0xFF1B7446),
    chartNegative: Color(0xFFB3261E),
    chartWarning: Color(0xFF8A5A00),
    chartInfo: Color(0xFF1B5FA8),
    progressTrack: Color(0xFFEDEDE8),
    progressFill: Color(0xFF151719),
    progressComplete: Color(0xFF1B7446),
    dataViz: [
      Color(0xFFDEDED8),
      Color(0xFFD9DAD4),
      Color(0xFFB9BBB4),
      Color(0xFF8B8F88),
      Color(0xFF3A3D3B),
    ],
  );

  static const LockinColors dark = LockinColors(
    canvas: Color(0xFF0C0D0E),
    surface: Color(0xFF141618),
    surfaceElevated: Color(0xFF202427),
    surfaceMuted: Color(0xFF1B1E20),
    surfaceSelected: Color(0xFF25292C),
    surfaceInverse: Color(0xFFF1F1ED),
    onSurfaceInverse: Color(0xFF0C0D0E),
    scrim: Color(0x99000000),
    ink: Color(0xFFF1F1ED),
    inkSecondary: Color(0xFFA6ABAF),
    inkTertiary: Color(0xFF8B9195),
    inkDisabled: Color(0xFF70767A),
    onPrimary: Color(0xFF0C0D0E),
    focusRing: Color(0xFFF1F1ED),
    focusRingOnInverse: Color(0xFF0C0D0E),
    border: Color(0xFF292C2F),
    borderStrong: Color(0xFF3B3F43),
    borderInteractive: Color(0xFF6D7377),
    borderDisabled: Color(0xFF3B3F43),
    stateHover: Color(0x14F1F1ED),
    statePressed: Color(0x1FF1F1ED),
    stateDragged: Color(0x29F1F1ED),
    disabledSurface: Color(0xFF2C3033),
    inputBackground: Color(0xFF141618),
    inputBackgroundDisabled: Color(0xFF1B1E20),
    inputBorder: Color(0xFF6D7377),
    inputBorderFocus: Color(0xFFF1F1ED),
    inputBorderError: Color(0xFFFF8A80),
    inputPlaceholder: Color(0xFFA6ABAF),
    navBackground: Color(0xFF0C0D0E),
    navBorder: Color(0xFF292C2F),
    navSelectedForeground: Color(0xFFF1F1ED),
    navUnselectedForeground: Color(0xFFA6ABAF),
    navIndicator: Color(0xFFF1F1ED),
    navHoverOverlay: Color(0x14F1F1ED),
    navPressedOverlay: Color(0x1FF1F1ED),
    success: Color(0xFF6FD39A),
    onSuccess: Color(0xFF0C0D0E),
    successTint: Color(0xFF10261A),
    warning: Color(0xFFE6B45C),
    onWarning: Color(0xFF0C0D0E),
    warningTint: Color(0xFF2A2112),
    danger: Color(0xFFFF8A80),
    onDanger: Color(0xFF0C0D0E),
    dangerTint: Color(0xFF2A1513),
    info: Color(0xFF8DBBF0),
    onInfo: Color(0xFF0C0D0E),
    infoTint: Color(0xFF101F2E),
    chartPrimary: Color(0xFFF1F1ED),
    chartSecondary: Color(0xFF6B7175),
    chartGrid: Color(0xFF292C2F),
    chartAxis: Color(0xFF3B3F43),
    chartTrack: Color(0xFF1B1E20),
    chartPositive: Color(0xFF6FD39A),
    chartNegative: Color(0xFFFF8A80),
    chartWarning: Color(0xFFE6B45C),
    chartInfo: Color(0xFF8DBBF0),
    progressTrack: Color(0xFF1B1E20),
    progressFill: Color(0xFFF1F1ED),
    progressComplete: Color(0xFF6FD39A),
    dataViz: [
      Color(0xFF292C2F),
      Color(0xFF2A2E30),
      Color(0xFF3D4245),
      Color(0xFF6B7175),
      Color(0xFFD6D8D4),
    ],
  );

  @override
  LockinColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceMuted,
    Color? surfaceSelected,
    Color? surfaceInverse,
    Color? onSurfaceInverse,
    Color? scrim,
    Color? ink,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? inkDisabled,
    Color? onPrimary,
    Color? focusRing,
    Color? focusRingOnInverse,
    Color? border,
    Color? borderStrong,
    Color? borderInteractive,
    Color? borderDisabled,
    Color? stateHover,
    Color? statePressed,
    Color? stateDragged,
    Color? disabledSurface,
    Color? inputBackground,
    Color? inputBackgroundDisabled,
    Color? inputBorder,
    Color? inputBorderFocus,
    Color? inputBorderError,
    Color? inputPlaceholder,
    Color? navBackground,
    Color? navBorder,
    Color? navSelectedForeground,
    Color? navUnselectedForeground,
    Color? navIndicator,
    Color? navHoverOverlay,
    Color? navPressedOverlay,
    Color? success,
    Color? onSuccess,
    Color? successTint,
    Color? warning,
    Color? onWarning,
    Color? warningTint,
    Color? danger,
    Color? onDanger,
    Color? dangerTint,
    Color? info,
    Color? onInfo,
    Color? infoTint,
    Color? chartPrimary,
    Color? chartSecondary,
    Color? chartGrid,
    Color? chartAxis,
    Color? chartTrack,
    Color? chartPositive,
    Color? chartNegative,
    Color? chartWarning,
    Color? chartInfo,
    Color? progressTrack,
    Color? progressFill,
    Color? progressComplete,
    List<Color>? dataViz,
  }) => LockinColors(
    canvas: canvas ?? this.canvas,
    surface: surface ?? this.surface,
    surfaceElevated: surfaceElevated ?? this.surfaceElevated,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    surfaceSelected: surfaceSelected ?? this.surfaceSelected,
    surfaceInverse: surfaceInverse ?? this.surfaceInverse,
    onSurfaceInverse: onSurfaceInverse ?? this.onSurfaceInverse,
    scrim: scrim ?? this.scrim,
    ink: ink ?? this.ink,
    inkSecondary: inkSecondary ?? this.inkSecondary,
    inkTertiary: inkTertiary ?? this.inkTertiary,
    inkDisabled: inkDisabled ?? this.inkDisabled,
    onPrimary: onPrimary ?? this.onPrimary,
    focusRing: focusRing ?? this.focusRing,
    focusRingOnInverse: focusRingOnInverse ?? this.focusRingOnInverse,
    border: border ?? this.border,
    borderStrong: borderStrong ?? this.borderStrong,
    borderInteractive: borderInteractive ?? this.borderInteractive,
    borderDisabled: borderDisabled ?? this.borderDisabled,
    stateHover: stateHover ?? this.stateHover,
    statePressed: statePressed ?? this.statePressed,
    stateDragged: stateDragged ?? this.stateDragged,
    disabledSurface: disabledSurface ?? this.disabledSurface,
    inputBackground: inputBackground ?? this.inputBackground,
    inputBackgroundDisabled:
        inputBackgroundDisabled ?? this.inputBackgroundDisabled,
    inputBorder: inputBorder ?? this.inputBorder,
    inputBorderFocus: inputBorderFocus ?? this.inputBorderFocus,
    inputBorderError: inputBorderError ?? this.inputBorderError,
    inputPlaceholder: inputPlaceholder ?? this.inputPlaceholder,
    navBackground: navBackground ?? this.navBackground,
    navBorder: navBorder ?? this.navBorder,
    navSelectedForeground: navSelectedForeground ?? this.navSelectedForeground,
    navUnselectedForeground:
        navUnselectedForeground ?? this.navUnselectedForeground,
    navIndicator: navIndicator ?? this.navIndicator,
    navHoverOverlay: navHoverOverlay ?? this.navHoverOverlay,
    navPressedOverlay: navPressedOverlay ?? this.navPressedOverlay,
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    successTint: successTint ?? this.successTint,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
    warningTint: warningTint ?? this.warningTint,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    dangerTint: dangerTint ?? this.dangerTint,
    info: info ?? this.info,
    onInfo: onInfo ?? this.onInfo,
    infoTint: infoTint ?? this.infoTint,
    chartPrimary: chartPrimary ?? this.chartPrimary,
    chartSecondary: chartSecondary ?? this.chartSecondary,
    chartGrid: chartGrid ?? this.chartGrid,
    chartAxis: chartAxis ?? this.chartAxis,
    chartTrack: chartTrack ?? this.chartTrack,
    chartPositive: chartPositive ?? this.chartPositive,
    chartNegative: chartNegative ?? this.chartNegative,
    chartWarning: chartWarning ?? this.chartWarning,
    chartInfo: chartInfo ?? this.chartInfo,
    progressTrack: progressTrack ?? this.progressTrack,
    progressFill: progressFill ?? this.progressFill,
    progressComplete: progressComplete ?? this.progressComplete,
    dataViz: dataViz ?? this.dataViz,
  );

  @override
  LockinColors lerp(covariant ThemeExtension<LockinColors>? other, double t) {
    if (other is! LockinColors) return this;
    Color lerpColor(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return LockinColors(
      canvas: lerpColor(canvas, other.canvas),
      surface: lerpColor(surface, other.surface),
      surfaceElevated: lerpColor(surfaceElevated, other.surfaceElevated),
      surfaceMuted: lerpColor(surfaceMuted, other.surfaceMuted),
      surfaceSelected: lerpColor(surfaceSelected, other.surfaceSelected),
      surfaceInverse: lerpColor(surfaceInverse, other.surfaceInverse),
      onSurfaceInverse: lerpColor(onSurfaceInverse, other.onSurfaceInverse),
      scrim: lerpColor(scrim, other.scrim),
      ink: lerpColor(ink, other.ink),
      inkSecondary: lerpColor(inkSecondary, other.inkSecondary),
      inkTertiary: lerpColor(inkTertiary, other.inkTertiary),
      inkDisabled: lerpColor(inkDisabled, other.inkDisabled),
      onPrimary: lerpColor(onPrimary, other.onPrimary),
      focusRing: lerpColor(focusRing, other.focusRing),
      focusRingOnInverse: lerpColor(
        focusRingOnInverse,
        other.focusRingOnInverse,
      ),
      border: lerpColor(border, other.border),
      borderStrong: lerpColor(borderStrong, other.borderStrong),
      borderInteractive: lerpColor(borderInteractive, other.borderInteractive),
      borderDisabled: lerpColor(borderDisabled, other.borderDisabled),
      stateHover: lerpColor(stateHover, other.stateHover),
      statePressed: lerpColor(statePressed, other.statePressed),
      stateDragged: lerpColor(stateDragged, other.stateDragged),
      disabledSurface: lerpColor(disabledSurface, other.disabledSurface),
      inputBackground: lerpColor(inputBackground, other.inputBackground),
      inputBackgroundDisabled: lerpColor(
        inputBackgroundDisabled,
        other.inputBackgroundDisabled,
      ),
      inputBorder: lerpColor(inputBorder, other.inputBorder),
      inputBorderFocus: lerpColor(inputBorderFocus, other.inputBorderFocus),
      inputBorderError: lerpColor(inputBorderError, other.inputBorderError),
      inputPlaceholder: lerpColor(inputPlaceholder, other.inputPlaceholder),
      navBackground: lerpColor(navBackground, other.navBackground),
      navBorder: lerpColor(navBorder, other.navBorder),
      navSelectedForeground: lerpColor(
        navSelectedForeground,
        other.navSelectedForeground,
      ),
      navUnselectedForeground: lerpColor(
        navUnselectedForeground,
        other.navUnselectedForeground,
      ),
      navIndicator: lerpColor(navIndicator, other.navIndicator),
      navHoverOverlay: lerpColor(navHoverOverlay, other.navHoverOverlay),
      navPressedOverlay: lerpColor(navPressedOverlay, other.navPressedOverlay),
      success: lerpColor(success, other.success),
      onSuccess: lerpColor(onSuccess, other.onSuccess),
      successTint: lerpColor(successTint, other.successTint),
      warning: lerpColor(warning, other.warning),
      onWarning: lerpColor(onWarning, other.onWarning),
      warningTint: lerpColor(warningTint, other.warningTint),
      danger: lerpColor(danger, other.danger),
      onDanger: lerpColor(onDanger, other.onDanger),
      dangerTint: lerpColor(dangerTint, other.dangerTint),
      info: lerpColor(info, other.info),
      onInfo: lerpColor(onInfo, other.onInfo),
      infoTint: lerpColor(infoTint, other.infoTint),
      chartPrimary: lerpColor(chartPrimary, other.chartPrimary),
      chartSecondary: lerpColor(chartSecondary, other.chartSecondary),
      chartGrid: lerpColor(chartGrid, other.chartGrid),
      chartAxis: lerpColor(chartAxis, other.chartAxis),
      chartTrack: lerpColor(chartTrack, other.chartTrack),
      chartPositive: lerpColor(chartPositive, other.chartPositive),
      chartNegative: lerpColor(chartNegative, other.chartNegative),
      chartWarning: lerpColor(chartWarning, other.chartWarning),
      chartInfo: lerpColor(chartInfo, other.chartInfo),
      progressTrack: lerpColor(progressTrack, other.progressTrack),
      progressFill: lerpColor(progressFill, other.progressFill),
      progressComplete: lerpColor(progressComplete, other.progressComplete),
      dataViz: List<Color>.generate(
        dataViz.length,
        (index) => lerpColor(dataViz[index], other.dataViz[index]),
        growable: false,
      ),
    );
  }
}
