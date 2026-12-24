// Widget tests for the shared Quiet Ledger page scaffold.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lockin/core/theme/app_theme.dart';
import 'package:lockin/core/widgets/lockin_page.dart';

void main() {
  testWidgets('renders optional header elements and wraps a long title', (
    tester,
  ) async {
    await tester.pumpWidget(
      const _TestApp(
        size: Size(320, 640),
        textScaler: TextScaler.linear(2),
        child: LockinPage(
          header: LockinPageHeader(
            overline: 'Today',
            title: 'A deliberately long editorial page title',
            supportingText: 'Supporting context that wraps naturally.',
            trailing: Icon(
              Icons.add,
              key: ValueKey<String>('header_trailing'),
            ),
            hero: true,
          ),
          body: Text('Page content'),
        ),
      ),
    );

    expect(find.text('TODAY'), findsOneWidget);
    expect(
      find.text('A deliberately long editorial page title'),
      findsOneWidget,
    );
    expect(
      find.text('Supporting context that wraps naturally.'),
      findsOneWidget,
    );
    // The trailing action aligns with the title row, not the overline.
    expect(
      tester
          .getTopLeft(
            find.byKey(const ValueKey<String>('header_trailing')),
          )
          .dy,
      tester
          .getTopLeft(find.text('A deliberately long editorial page title'))
          .dy,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses compact, medium, and expanded page margins', (
    tester,
  ) async {
    for (final size in const [
      Size(599, 800),
      Size(600, 800),
      Size(1024, 800),
    ]) {
      await tester.pumpWidget(
        _TestApp(
          size: size,
          child: const LockinPage(
            body: Text('Content'),
            bottomClearance: LockinPageBottomClearance.none,
          ),
        ),
      );

      final paddingFinder = find.ancestor(
        of: find.byKey(const ValueKey<String>('lockin_page_content')),
        matching: find.byType(Padding),
      );
      expect(paddingFinder, findsWidgets);
      final padding = tester
          .widgetList<Padding>(paddingFinder)
          .firstWhere((item) => item.padding.resolve(TextDirection.ltr).left > 0);
      final edgeInsets = padding.padding.resolve(TextDirection.ltr);
      expect(edgeInsets.left, size.width < 600 ? 20 : size.width < 1024 ? 24 : 32);
    }
  });

  testWidgets('caps reading, data, form, and auth content widths', (
    tester,
  ) async {
    for (final mode in LockinPageContentWidth.values) {
      await tester.pumpWidget(
        _TestApp(
          size: const Size(1200, 800),
          child: LockinPage(
            contentWidth: mode,
            bottomClearance: LockinPageBottomClearance.none,
            body: const Text('Content'),
          ),
        ),
      );

      final constrained = tester.widget<ConstrainedBox>(
        find.byKey(const ValueKey<String>('lockin_page_content')),
      );
      final expected = switch (mode) {
        LockinPageContentWidth.fluid => double.infinity,
        LockinPageContentWidth.reading => 720.0,
        LockinPageContentWidth.data => 960.0,
        LockinPageContentWidth.form => 560.0,
        LockinPageContentWidth.auth => 400.0,
      };
      expect(constrained.constraints.maxWidth, expected);
    }
  });

  testWidgets('scrolls and exposes a sticky footer', (tester) async {
    await tester.pumpWidget(
      const _TestApp(
        size: Size(360, 640),
        child: LockinPage(
          scrollable: true,
          bottomClearance: LockinPageBottomClearance.fullScreen,
          body: SizedBox(height: 900),
          footer: Text('Save'),
        ),
      ),
    );

    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports non-scrollable fixed content', (tester) async {
    await tester.pumpWidget(
      const _TestApp(
        size: Size(600, 800),
        child: LockinPage(
          scrollable: false,
          bottomClearance: LockinPageBottomClearance.none,
          body: Text('Fixed content'),
        ),
      ),
    );

    expect(find.byType(CustomScrollView), findsNothing);
    expect(find.text('Fixed content'), findsOneWidget);
  });

  testWidgets('renders optional sections after the body', (tester) async {
    await tester.pumpWidget(
      const _TestApp(
        size: Size(360, 640),
        child: LockinPage(
          body: Text('Body content'),
          sections: [Text('Section content')],
          bottomClearance: LockinPageBottomClearance.none,
        ),
      ),
    );

    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.text('Body content'), findsOneWidget);
    expect(find.text('Section content'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Section content')).dy,
      greaterThan(tester.getTopLeft(find.text('Body content')).dy),
    );
  });

  testWidgets('handles keyboard inset and full-screen safe bottom', (
    tester,
  ) async {
    await tester.pumpWidget(
      const _TestApp(
        size: Size(320, 640),
        viewPaddingBottom: 34,
        viewInsetsBottom: 300,
        child: LockinPage(
          bottomClearance: LockinPageBottomClearance.fullScreen,
          body: TextField(),
          footer: Text('Continue'),
        ),
      ),
    );

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    // The safe area consumes the 34px inset once; scroll content adds only 32.
    final sliverPadding = tester.widget<SliverPadding>(
      find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(SliverPadding),
      ),
    );
    expect(sliverPadding.padding.resolve(TextDirection.ltr).bottom, 32);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders in light and dark themes', (tester) async {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await tester.pumpWidget(
        _TestApp(
          size: const Size(360, 640),
          theme: theme,
          child: const LockinPage(
            header: LockinPageHeader(title: 'Theme page'),
            body: Text('Content'),
            bottomClearance: LockinPageBottomClearance.none,
          ),
        ),
      );
      expect(find.text('Theme page'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('reports measured navigation height to descendants', (
    tester,
  ) async {
    await tester.pumpWidget(
      _TestApp(
        size: const Size(360, 640),
        child: LockinNavigationMetricsScope(
          child: Column(
            children: [
              const LockinNavigationHeightReporter(
                child: SizedBox(height: 88),
              ),
              Builder(
                builder: (context) {
                  final metrics = lockinNavigationMetricsOf(context);
                  return Text(metrics.height.toString());
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('88.0'), findsOneWidget);
  });

  testWidgets('derives navigation clearance from the measured bar height', (
    tester,
  ) async {
    await tester.pumpWidget(
      const _TestApp(
        size: Size(360, 640),
        child: LockinNavigationMetricsScope(
          child: Column(
            children: [
              LockinNavigationHeightReporter(
                child: SizedBox(height: 88),
              ),
              Expanded(
                child: LockinPage(body: Text('Content')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    final sliverPadding = tester.widget<SliverPadding>(
      find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(SliverPadding),
      ),
    );
    // Rendered bar height (88) plus the 24 space6 clearance.
    expect(sliverPadding.padding.resolve(TextDirection.ltr).bottom, 112);
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp({
    required this.size,
    required this.child,
    this.theme,
    this.textScaler = const TextScaler.linear(1),
    this.viewPaddingBottom = 0,
    this.viewInsetsBottom = 0,
  });

  final Size size;
  final Widget child;
  final ThemeData? theme;
  final TextScaler textScaler;
  final double viewPaddingBottom;
  final double viewInsetsBottom;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQueryData(
      size: size,
      padding: EdgeInsets.only(bottom: viewPaddingBottom),
      viewPadding: EdgeInsets.only(bottom: viewPaddingBottom),
      viewInsets: EdgeInsets.only(bottom: viewInsetsBottom),
      textScaler: textScaler,
    ),
    child: MaterialApp(
      theme: theme ?? AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: Scaffold(body: child),
    ),
  );
}
