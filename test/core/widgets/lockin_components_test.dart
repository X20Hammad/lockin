// Widget tests for shared Quiet Ledger panel, heading, state, and control components.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lockin/core/theme/app_theme.dart';
import 'package:lockin/core/theme/lockin_colors.dart';
import 'package:lockin/core/theme/lockin_typography.dart';
import 'package:lockin/core/widgets/lockin_components.dart';

void main() {
  testWidgets('renders LockinPanel with Quiet Ledger surface tokens', (
    tester,
  ) async {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      final colors = theme.extension<LockinColors>()!;
      await tester.pumpWidget(
        _TestApp(
          theme: theme,
          child: const LockinPanel(child: Text('Panel')),
        ),
      );

      expect(find.text('Panel'), findsOneWidget);
      final decoration = _panelDecoration(tester);
      expect(decoration.color, colors.surface);
      expect(decoration.gradient, isNull);
      expect(decoration.boxShadow, isNull);
      expect(decoration.borderRadius, BorderRadius.circular(8));

      final border = decoration.border! as Border;
      expect(border.top.color, colors.border);
      expect(border.top.width, 1);

      final padding = tester.widget<Padding>(
        _firstDescendant(LockinPanel, Padding),
      );
      expect(padding.padding, const EdgeInsets.all(20));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('LockinPanel emphasis uses an ink border without a glow', (
    tester,
  ) async {
    final theme = AppTheme.lightTheme;
    final colors = theme.extension<LockinColors>()!;
    await tester.pumpWidget(
      _TestApp(
        theme: theme,
        child: const LockinPanel(
          accent: true,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Text('Emphasized'),
        ),
      ),
    );

    final decoration = _panelDecoration(tester);
    expect(decoration.color, colors.surface);
    expect(decoration.gradient, isNull);
    expect(decoration.boxShadow, isNull);
    final border = decoration.border! as Border;
    expect(border.top.color, colors.ink);
    expect(border.top.width, 1.5);

    final padding = tester.widget<Padding>(
      _firstDescendant(LockinPanel, Padding),
    );
    expect(
      padding.padding,
      const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    );
  });

  testWidgets('renders LockinSectionHeading typography and optional content', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      final colors = theme.extension<LockinColors>()!;
      final typography = theme.extension<LockinTypography>()!;
      var tapped = false;

      await tester.pumpWidget(
        _TestApp(
          theme: theme,
          child: LockinSectionHeading(
            title: 'Top 3',
            eyebrow: 'Today',
            action: 'All tasks',
            onAction: () => tapped = true,
          ),
        ),
      );

      final title = tester.widget<Text>(find.text('Top 3'));
      expect(title.style, typography.titleL.copyWith(color: colors.ink));
      expect(
        tester.getSemantics(find.text('Top 3')),
        isSemantics(label: 'Top 3', isHeader: true),
      );
      final contextLabel = tester.widget<Text>(find.text('Today'));
      expect(
        contextLabel.style,
        typography.bodyS.copyWith(color: colors.inkSecondary),
      );
      expect(find.text('TODAY'), findsNothing);

      final headingPadding = tester.widget<Padding>(
        _firstDescendant(LockinSectionHeading, Padding),
      );
      expect(headingPadding.padding, const EdgeInsets.fromLTRB(0, 32, 0, 12));
      expect(
        find.descendant(
          of: find.byType(LockinSectionHeading),
          matching: find.byType(DecoratedBox),
        ),
        findsNothing,
      );

      final buttonFinder = find.widgetWithText(TextButton, 'All tasks');
      expect(buttonFinder, findsOneWidget);
      expect(tester.getSize(buttonFinder).height, greaterThanOrEqualTo(48));
      await tester.tap(buttonFinder);
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    }
    semantics.dispose();
  });

  testWidgets('LockinSectionHeading omits optional context and action', (
    tester,
  ) async {
    await tester.pumpWidget(
      const _TestApp(
        theme: null,
        child: LockinSectionHeading(title: 'Challenges'),
      ),
    );

    expect(find.text('Challenges'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
    expect(find.byType(Text), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('LockinSectionHeading wraps at 320px and 200% text scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      _TestApp(
        theme: AppTheme.lightTheme,
        size: const Size(320, 640),
        textScaler: const TextScaler.linear(2),
        child: SingleChildScrollView(
          child: LockinSectionHeading(
            title: 'A deliberately long section heading that wraps',
            eyebrow: 'Context that follows the heading',
            action: 'Choose tasks',
            onAction: () {},
          ),
        ),
      ),
    );

    expect(
      find.text('A deliberately long section heading that wraps'),
      findsOneWidget,
    );
    expect(find.text('Choose tasks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders LockinEyebrow with the overline token in both themes', (
    tester,
  ) async {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      final colors = theme.extension<LockinColors>()!;
      final typography = theme.extension<LockinTypography>()!;
      await tester.pumpWidget(
        _TestApp(theme: theme, child: const LockinEyebrow('Daily progress')),
      );

      final eyebrow = tester.widget<Text>(find.text('DAILY PROGRESS'));
      expect(
        eyebrow.style,
        typography.overline.copyWith(color: colors.inkSecondary),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('renders LockinEmptyState with danger and action tokens', (
    tester,
  ) async {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      final colors = theme.extension<LockinColors>()!;
      final typography = theme.extension<LockinTypography>()!;
      var retried = false;
      await tester.pumpWidget(
        _TestApp(
          theme: theme,
          child: LockinEmptyState(
            icon: Icons.error_outline,
            title: "Tasks couldn't load.",
            message: 'Try again. Your data is stored on this device.',
            actionLabel: 'Retry',
            onAction: () => retried = true,
            danger: true,
          ),
        ),
      );

      final icon = tester.widget<Icon>(find.byIcon(Icons.error_outline));
      expect(icon.size, 32);
      expect(icon.color, colors.danger);
      final title = tester.widget<Text>(find.text("Tasks couldn't load."));
      expect(title.style, typography.titleL.copyWith(color: colors.ink));
      final message = tester.widget<Text>(
        find.text('Try again. Your data is stored on this device.'),
      );
      expect(
        message.style,
        typography.bodyM.copyWith(color: colors.inkSecondary),
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
      expect(retried, isTrue);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('builds a styled lockinChoiceChip and form section label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final theme = AppTheme.lightTheme;
    final colors = theme.extension<LockinColors>()!;
    final typography = theme.extension<LockinTypography>()!;
    var tapped = false;
    await tester.pumpWidget(
      _TestApp(
        theme: theme,
        child: Builder(
          builder: (context) => Column(
            children: [
              const LockinFormSectionLabel('Priority'),
              lockinChoiceChip(
                context: context,
                key: const ValueKey<String>('shared-chip'),
                label: 'Work',
                selected: true,
                onTap: () => tapped = true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.text('Priority')),
      isSemantics(label: 'Priority', isHeader: true),
    );
    final label = tester.widget<Text>(find.text('Priority'));
    expect(label.style, typography.titleL.copyWith(color: colors.ink));
    final chip = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey<String>('shared-chip')),
    );
    expect(chip.selected, isTrue);
    expect(chip.selectedColor, colors.ink);
    expect(chip.backgroundColor, colors.canvas);
    expect(
      chip.labelStyle,
      typography.labelM.copyWith(color: colors.onPrimary),
    );
    await tester.tap(find.byKey(const ValueKey<String>('shared-chip')));
    expect(tapped, isTrue);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}

BoxDecoration _panelDecoration(WidgetTester tester) {
  final decorated = tester.widget<DecoratedBox>(
    _firstDescendant(LockinPanel, DecoratedBox),
  );
  return decorated.decoration as BoxDecoration;
}

Finder _firstDescendant(Type ancestor, Type descendant) => find
    .descendant(of: find.byType(ancestor), matching: find.byType(descendant))
    .first;

class _TestApp extends StatelessWidget {
  const _TestApp({
    required this.theme,
    required this.child,
    this.size = const Size(360, 640),
    this.textScaler = const TextScaler.linear(1),
  });

  final ThemeData? theme;
  final Widget child;
  final Size size;
  final TextScaler textScaler;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQueryData(size: size, textScaler: textScaler),
    child: MaterialApp(
      theme: theme ?? AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      themeAnimationDuration: Duration.zero,
      home: Scaffold(body: child),
    ),
  );
}
