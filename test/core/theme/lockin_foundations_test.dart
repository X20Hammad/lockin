// Focused tests for the Lockin 2.0 UI foundation tokens.

import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lockin/core/theme/app_theme.dart';
import 'package:lockin/core/theme/lockin_colors.dart';
import 'package:lockin/core/theme/lockin_dimensions.dart';
import 'package:lockin/core/theme/lockin_layout.dart';
import 'package:lockin/core/theme/lockin_spacing.dart';
import 'package:lockin/core/theme/lockin_typography.dart';

void main() {
  group('LockinColors', () {
    test('light and dark values match approved tokens', () {
      expect(LockinColors.light.canvas, const Color(0xFFF6F6F3));
      expect(LockinColors.light.ink, const Color(0xFF151719));
      expect(LockinColors.light.success, const Color(0xFF1B7446));
      expect(LockinColors.dark.canvas, const Color(0xFF0C0D0E));
      expect(LockinColors.dark.ink, const Color(0xFFF1F1ED));
      expect(LockinColors.dark.success, const Color(0xFF6FD39A));
    });

    test('copyWith replaces only requested values', () {
      final changed = LockinColors.light.copyWith(
        canvas: const Color(0xFF010203),
        ink: const Color(0xFF040506),
      );
      expect(changed.canvas, const Color(0xFF010203));
      expect(changed.ink, const Color(0xFF040506));
      expect(changed.surface, LockinColors.light.surface);
    });

    test('lerp interpolates colours and data visualisation steps', () {
      final mixed = LockinColors.light.lerp(LockinColors.dark, 0.5);
      expect(mixed, isA<LockinColors>());
      expect(mixed.canvas, Color.lerp(LockinColors.light.canvas, LockinColors.dark.canvas, 0.5));
      expect(
        mixed.dataViz[4],
        Color.lerp(LockinColors.light.dataViz[4], LockinColors.dark.dataViz[4], 0.5),
      );
    });

    test('approved text and functional contrast is preserved', () {
      expect(_contrastRatio(LockinColors.light.ink, LockinColors.light.canvas), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(LockinColors.light.inkSecondary, LockinColors.light.surfaceSelected), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(LockinColors.light.inkTertiary, LockinColors.light.surfaceSelected), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(LockinColors.dark.ink, LockinColors.dark.canvas), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(LockinColors.dark.inkSecondary, LockinColors.dark.surfaceSelected), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(LockinColors.dark.inkTertiary, LockinColors.dark.surfaceSelected), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(LockinColors.light.success, LockinColors.light.canvas), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(LockinColors.light.warning, LockinColors.light.canvas), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(LockinColors.light.danger, LockinColors.light.canvas), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(LockinColors.light.info, LockinColors.light.canvas), greaterThanOrEqualTo(4.5));
    });
  });

  group('LockinTypography', () {
    test('all 15 tokens match finalized metrics', () {
      final type = LockinTypography.standard;
      expect(type.displayXL.fontSize, 40);
      expect(type.displayXL.height, 1.1);
      expect(type.displayL.fontSize, 32);
      expect(type.titleL.fontSize, 20);
      expect(type.bodyL.fontSize, 16);
      expect(type.labelM.fontSize, 12);
      expect(type.overline.letterSpacing, 1.2);
      expect(type.numericL.fontFeatures, contains(const FontFeature.tabularFigures()));
      expect(type.timer.fontSize, 64);
      expect(type.timer.fontFeatures, contains(const FontFeature.tabularFigures()));
      expect(LockinTypography.timerExpanded.fontSize, 72);
    });

    test('copyWith and lerp preserve the typography contract', () {
      const bodyOverride = TextStyle(fontSize: 18);
      const titleOverride = TextStyle(fontSize: 30);
      final changed = LockinTypography.standard.copyWith(bodyL: bodyOverride);
      expect(changed.bodyL.fontSize, 18);
      expect(changed.displayL, LockinTypography.standard.displayL);
      final mixed = LockinTypography.standard.lerp(
        LockinTypography.standard.copyWith(titleL: titleOverride),
        0.5,
      );
      expect(mixed, isA<LockinTypography>());
    });
  });

  test('spacing and dimensions use approved constants', () {
    expect(LockinSpacing.space1, 4);
    expect(LockinSpacing.space16, 64);
    expect(LockinSpacing.hairline, 1);
    expect(LockinDimensions.touchTarget, 48);
    expect(LockinDimensions.appBarHeight, 56);
    expect(LockinDimensions.taskRowMinHeight, 64);
    expect(LockinDimensions.timerRingMax, 320);
  });

  test('responsive breakpoints and margins are exact', () {
    expect(LockinLayout.windowClassForWidth(599), LockinWindowClass.compact);
    expect(LockinLayout.windowClassForWidth(600), LockinWindowClass.medium);
    expect(LockinLayout.windowClassForWidth(1023), LockinWindowClass.medium);
    expect(LockinLayout.windowClassForWidth(1024), LockinWindowClass.expanded);
    expect(LockinLayoutValues.forWidth(599).pageMargin, 20);
    expect(LockinLayoutValues.forWidth(600).pageMargin, 24);
    expect(LockinLayoutValues.forWidth(1024).pageMargin, 32);
  });

  test('content caps and Material theme integration are explicit', () {
    expect(LockinLayout.readingMaxWidth, 720);
    expect(LockinLayout.dataMaxWidth, 960);
    expect(LockinLayout.formMaxWidth, 560);
    expect(LockinLayout.authMaxWidth, 400);
    expect(LockinLayout.dialogMaxWidth, 480);
    expect(LockinLayout.bottomSheetMaxWidth, 640);
    expect(LockinLayout.bottomNavigationMaxWidth, 720);

    final light = AppTheme.lightTheme;
    final dark = AppTheme.darkTheme;
    expect(light.colorScheme.brightness, Brightness.light);
    expect(dark.colorScheme.brightness, Brightness.dark);
    expect(light.colorScheme.surfaceTint, const Color(0x00000000));
    expect(dark.colorScheme.surfaceTint, const Color(0x00000000));
    expect(light.extension<LockinColors>(), isNotNull);
    expect(dark.extension<LockinColors>(), isNotNull);
    expect(light.extension<LockinTypography>(), isNotNull);
  });
}

double _contrastRatio(Color foreground, Color background) {
  final first = _luminance(foreground);
  final second = _luminance(background);
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}

double _luminance(Color color) {
  double channel(double normalized) {
    return normalized <= 0.03928
        ? normalized / 12.92
        : math.pow((normalized + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}
