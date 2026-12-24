// Quiet Ledger typography tokens and Material TextTheme mapping.

import 'package:material_ui/material_ui.dart';

/// Immutable colour-free typography tokens for the Quiet Ledger.
@immutable
class LockinTypography extends ThemeExtension<LockinTypography> {
  const LockinTypography({
    required this.displayXL,
    required this.displayL,
    required this.displayM,
    required this.titleL,
    required this.titleM,
    required this.titleS,
    required this.bodyL,
    required this.bodyM,
    required this.bodyS,
    required this.labelL,
    required this.labelM,
    required this.overline,
    required this.numericL,
    required this.numericM,
    required this.timer,
  });

  final TextStyle displayXL;
  final TextStyle displayL;
  final TextStyle displayM;
  final TextStyle titleL;
  final TextStyle titleM;
  final TextStyle titleS;
  final TextStyle bodyL;
  final TextStyle bodyM;
  final TextStyle bodyS;
  final TextStyle labelL;
  final TextStyle labelM;
  final TextStyle overline;
  final TextStyle numericL;
  final TextStyle numericM;
  final TextStyle timer;

  static const LockinTypography standard = LockinTypography(
    displayXL: TextStyle(fontFamily: 'Newsreader', fontSize: 40, height: 1.1,
      fontWeight: FontWeight.w500, letterSpacing: -1.0),
    displayL: TextStyle(fontFamily: 'Newsreader', fontSize: 32, height: 1.1875,
      fontWeight: FontWeight.w500, letterSpacing: -0.6),
    displayM: TextStyle(fontFamily: 'Newsreader', fontSize: 26, height: 1.2308,
      fontWeight: FontWeight.w500, letterSpacing: -0.4),
    titleL: TextStyle(fontFamily: 'Archivo', fontSize: 20, height: 1.3,
      fontWeight: FontWeight.w600, letterSpacing: -0.2),
    titleM: TextStyle(fontFamily: 'Archivo', fontSize: 16, height: 1.375,
      fontWeight: FontWeight.w600, letterSpacing: 0),
    titleS: TextStyle(fontFamily: 'Archivo', fontSize: 14, height: 1.4286,
      fontWeight: FontWeight.w600, letterSpacing: 0),
    bodyL: TextStyle(fontFamily: 'Archivo', fontSize: 16, height: 1.5,
      fontWeight: FontWeight.w400, letterSpacing: 0),
    bodyM: TextStyle(fontFamily: 'Archivo', fontSize: 14, height: 1.5714,
      fontWeight: FontWeight.w400, letterSpacing: 0),
    bodyS: TextStyle(fontFamily: 'Archivo', fontSize: 13, height: 1.3846,
      fontWeight: FontWeight.w400, letterSpacing: 0),
    labelL: TextStyle(fontFamily: 'Archivo', fontSize: 14, height: 1.2857,
      fontWeight: FontWeight.w600, letterSpacing: 0.1),
    labelM: TextStyle(fontFamily: 'Archivo', fontSize: 12, height: 1.3333,
      fontWeight: FontWeight.w500, letterSpacing: 0.2),
    overline: TextStyle(fontFamily: 'Archivo', fontSize: 11, height: 1.4545,
      fontWeight: FontWeight.w600, letterSpacing: 1.2),
    numericL: TextStyle(fontFamily: 'Archivo', fontSize: 40, height: 1.1,
      fontWeight: FontWeight.w600, letterSpacing: -0.5,
      fontFeatures: [FontFeature.tabularFigures()]),
    numericM: TextStyle(fontFamily: 'Archivo', fontSize: 24, height: 1.1667,
      fontWeight: FontWeight.w600, letterSpacing: -0.2,
      fontFeatures: [FontFeature.tabularFigures()]),
    timer: TextStyle(fontFamily: 'Archivo', fontSize: 64, height: 1.0,
      fontWeight: FontWeight.w500, letterSpacing: -2.0,
      fontFeatures: [FontFeature.tabularFigures()]),
  );

  static TextStyle get timerExpanded => const TextStyle(
    fontFamily: 'Archivo',
    fontSize: 72,
    height: 1.0,
    fontWeight: FontWeight.w500,
    letterSpacing: -2.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  @override
  LockinTypography copyWith({
    TextStyle? displayXL,
    TextStyle? displayL,
    TextStyle? displayM,
    TextStyle? titleL,
    TextStyle? titleM,
    TextStyle? titleS,
    TextStyle? bodyL,
    TextStyle? bodyM,
    TextStyle? bodyS,
    TextStyle? labelL,
    TextStyle? labelM,
    TextStyle? overline,
    TextStyle? numericL,
    TextStyle? numericM,
    TextStyle? timer,
  }) => LockinTypography(
    displayXL: displayXL ?? this.displayXL,
    displayL: displayL ?? this.displayL,
    displayM: displayM ?? this.displayM,
    titleL: titleL ?? this.titleL,
    titleM: titleM ?? this.titleM,
    titleS: titleS ?? this.titleS,
    bodyL: bodyL ?? this.bodyL,
    bodyM: bodyM ?? this.bodyM,
    bodyS: bodyS ?? this.bodyS,
    labelL: labelL ?? this.labelL,
    labelM: labelM ?? this.labelM,
    overline: overline ?? this.overline,
    numericL: numericL ?? this.numericL,
    numericM: numericM ?? this.numericM,
    timer: timer ?? this.timer,
  );

  @override
  LockinTypography lerp(
    covariant ThemeExtension<LockinTypography>? other,
    double t,
  ) {
    if (other is! LockinTypography) return this;
    return LockinTypography(
      displayXL: TextStyle.lerp(displayXL, other.displayXL, t)!,
      displayL: TextStyle.lerp(displayL, other.displayL, t)!,
      displayM: TextStyle.lerp(displayM, other.displayM, t)!,
      titleL: TextStyle.lerp(titleL, other.titleL, t)!,
      titleM: TextStyle.lerp(titleM, other.titleM, t)!,
      titleS: TextStyle.lerp(titleS, other.titleS, t)!,
      bodyL: TextStyle.lerp(bodyL, other.bodyL, t)!,
      bodyM: TextStyle.lerp(bodyM, other.bodyM, t)!,
      bodyS: TextStyle.lerp(bodyS, other.bodyS, t)!,
      labelL: TextStyle.lerp(labelL, other.labelL, t)!,
      labelM: TextStyle.lerp(labelM, other.labelM, t)!,
      overline: TextStyle.lerp(overline, other.overline, t)!,
      numericL: TextStyle.lerp(numericL, other.numericL, t)!,
      numericM: TextStyle.lerp(numericM, other.numericM, t)!,
      timer: TextStyle.lerp(timer, other.timer, t)!,
    );
  }
}

/// Builds the Material TextTheme from the custom typography tokens.
TextTheme buildLockinTextTheme(LockinTypography type) {
  return TextTheme(
    displayLarge: type.displayXL,
    displayMedium: type.displayL,
    displaySmall: type.displayM,
    headlineLarge: type.displayM,
    headlineMedium: type.titleL,
    headlineSmall: type.titleM,
    titleLarge: type.titleL,
    titleMedium: type.titleM,
    titleSmall: type.titleS,
    bodyLarge: type.bodyL,
    bodyMedium: type.bodyM,
    bodySmall: type.bodyS,
    labelLarge: type.labelL,
    labelMedium: type.labelM,
    labelSmall: type.labelM,
  );
}
