// Widget tests for the app-wide clamping scroll behavior without overscroll UI.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lockin/core/theme/app_theme.dart';
import 'package:lockin/core/theme/lockin_scroll_behavior.dart';

void main() {
  testWidgets('falls back to clamping physics on every platform', (
    tester,
  ) async {
    const behavior = LockinScrollBehavior();
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      late ScrollPhysics physics;
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey<TargetPlatform>(platform),
          theme: AppTheme.lightTheme,
          scrollBehavior: behavior,
          home: Builder(
            builder: (context) {
              physics = ScrollConfiguration.of(context)
                  .getScrollPhysics(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pump();
      expect(platform, platform);
      expect(physics, isA<ClampingScrollPhysics>());
    }
  });

  testWidgets(
    'scrolled page has no stretch or glow indicator and clamps edge drag',
    (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          scrollBehavior: const LockinScrollBehavior(),
          home: Scaffold(
            body: ListView.builder(
              controller: controller,
              itemCount: 30,
              itemBuilder: (_, index) =>
                  SizedBox(height: 64, child: Text('Row $index')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
      expect(find.byType(GlowingOverscrollIndicator), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, 180));
      await tester.pump();
      expect(controller.offset, 0);
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
      expect(find.byType(GlowingOverscrollIndicator), findsNothing);

      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      final atBottom = controller.offset;
      await tester.drag(find.byType(ListView), const Offset(0, -180));
      await tester.pump();
      expect(controller.offset, atBottom);
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
      expect(find.byType(GlowingOverscrollIndicator), findsNothing);
    },
  );

  testWidgets('content-fitting pages stay fixed and do not scroll', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        scrollBehavior: const LockinScrollBehavior(),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [SizedBox(height: 120, child: Text('Short page'))],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.maxScrollExtent, 0);
    await tester.drag(find.text('Short page'), const Offset(0, 160));
    await tester.pump();
    expect(scrollable.position.pixels, 0);
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    expect(find.byType(GlowingOverscrollIndicator), findsNothing);
  });

  testWidgets('pull-to-refresh still triggers with the custom behavior', (
    tester,
  ) async {
    var refreshed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        scrollBehavior: const LockinScrollBehavior(),
        home: Scaffold(
          body: RefreshIndicator(
            onRefresh: () async {
              refreshed = true;
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: 20,
              itemBuilder: (_, index) =>
                  SizedBox(height: 64, child: Text('Refresh row $index')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.fling(find.byType(ListView), const Offset(0, 320), 800);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(refreshed, isTrue);
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    expect(find.byType(GlowingOverscrollIndicator), findsNothing);
  });
}
