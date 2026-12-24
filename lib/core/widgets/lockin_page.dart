// Reusable Quiet Ledger page scaffold with responsive headers and clearance.

import 'package:material_ui/material_ui.dart';

import '../theme/lockin_colors.dart';
import '../theme/lockin_dimensions.dart';
import '../theme/lockin_layout.dart';
import '../theme/lockin_spacing.dart';
import '../theme/lockin_typography.dart';

/// Supported content-width modes for Lockin pages.
enum LockinPageContentWidth { fluid, reading, data, form, auth }

/// Bottom-clearance behavior for Lockin pages.
enum LockinPageBottomClearance { none, navigation, fullScreen }

/// Measured bottom-navigation metrics shared with Lockin pages.
@immutable
class LockinNavigationMetrics {
  const LockinNavigationMetrics({required this.height});

  final double height;
}

/// Provides the actual rendered bottom-navigation height to descendant pages.
class LockinNavigationMetricsScope extends StatefulWidget {
  const LockinNavigationMetricsScope({super.key, required this.child});

  final Widget child;

  @override
  State<LockinNavigationMetricsScope> createState() =>
      _LockinNavigationMetricsScopeState();
}

class _LockinNavigationMetricsScopeState
    extends State<LockinNavigationMetricsScope> {
  double _height = LockinDimensions.bottomNavigationMinHeight;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _height =
        LockinDimensions.bottomNavigationMinHeight +
        MediaQuery.paddingOf(context).bottom;
  }

  void _updateHeight(double height) {
    if ((_height - height).abs() < 0.5 || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (_height - height).abs() >= 0.5) {
        setState(() => _height = height);
      }
    });
  }

  @override
  Widget build(BuildContext context) => _LockinNavigationMetricsInherited(
    metrics: LockinNavigationMetrics(height: _height),
    updateHeight: _updateHeight,
    child: widget.child,
  );
}

class _LockinNavigationMetricsInherited extends InheritedWidget {
  const _LockinNavigationMetricsInherited({
    required this.metrics,
    required this.updateHeight,
    required super.child,
  });

  final LockinNavigationMetrics metrics;
  final ValueChanged<double> updateHeight;

  @override
  bool updateShouldNotify(_LockinNavigationMetricsInherited oldWidget) =>
      metrics.height != oldWidget.metrics.height;
}

/// Reports the rendered bottom-navigation height to the metrics scope.
class LockinNavigationHeightReporter extends StatefulWidget {
  const LockinNavigationHeightReporter({super.key, required this.child});

  final Widget child;

  @override
  State<LockinNavigationHeightReporter> createState() =>
      _LockinNavigationHeightReporterState();
}

class _LockinNavigationHeightReporterState
    extends State<LockinNavigationHeightReporter> {
  final GlobalKey _sizeKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reportSize());
  }

  @override
  void didUpdateWidget(LockinNavigationHeightReporter oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reportSize());
  }

  void _reportSize() {
    final inherited = context
        .getInheritedWidgetOfExactType<_LockinNavigationMetricsInherited>();
    final renderObject = _sizeKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox &&
        renderObject.hasSize &&
        renderObject.size.height.isFinite) {
      inherited?.updateHeight(renderObject.size.height);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inherited = context
        .getInheritedWidgetOfExactType<_LockinNavigationMetricsInherited>();
    final measuredHeight = _sizeKey.currentContext?.findRenderObject();
    if (measuredHeight is RenderBox &&
        measuredHeight.hasSize &&
        measuredHeight.size.height.isFinite) {
      inherited?.updateHeight(measuredHeight.size.height);
    }
    return SizedBox(key: _sizeKey, child: widget.child);
  }
}

/// Reads the measured bottom-navigation height for page clearance.
LockinNavigationMetrics lockinNavigationMetricsOf(BuildContext context) {
  final inherited =
      context
          .dependOnInheritedWidgetOfExactType<
            _LockinNavigationMetricsInherited
          >();
  if (inherited != null) return inherited.metrics;

  final bottomInset = MediaQuery.paddingOf(context).bottom;
  return LockinNavigationMetrics(
    height:
        LockinDimensions.bottomNavigationMinHeight +
        bottomInset,
  );
}

/// Reusable editorial page header for standard Lockin pages.
class LockinPageHeader extends StatelessWidget {
  const LockinPageHeader({
    super.key,
    this.overline,
    required this.title,
    this.supportingText,
    this.trailing,
    this.hero = false,
  });

  final String? overline;
  final String title;
  final String? supportingText;
  final Widget? trailing;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final layout = LockinLayout.of(context);
    final topPadding = layout.windowClass == LockinWindowClass.compact
        ? LockinSpacing.space5
        : LockinSpacing.space6;

    return Padding(
      padding: EdgeInsets.only(
        top: topPadding,
        bottom: LockinSpacing.space6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (overline != null) ...[
            Text(
              overline!.toUpperCase(),
              style: typography.overline.copyWith(color: colors.inkSecondary),
            ),
            const SizedBox(height: LockinSpacing.space1),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: (hero ? typography.displayXL : typography.displayL)
                      .copyWith(color: colors.ink),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: LockinSpacing.space2),
                trailing!,
              ],
            ],
          ),
          if (supportingText != null) ...[
            const SizedBox(height: LockinSpacing.space2),
            Text(
              supportingText!,
              style: typography.bodyM.copyWith(color: colors.inkSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// A reusable scaffold for standard and detail Lockin pages.
class LockinPage extends StatelessWidget {
  const LockinPage({
    super.key,
    this.appBarTitle,
    this.appBarLeading,
    this.appBarActions,
    this.header,
    this.body,
    this.sections,
    this.footer,
    this.scrollable = true,
    this.contentWidth = LockinPageContentWidth.reading,
    this.bottomClearance = LockinPageBottomClearance.navigation,
  });

  final String? appBarTitle;
  final Widget? appBarLeading;
  final List<Widget>? appBarActions;
  final LockinPageHeader? header;
  final Widget? body;

  /// Additional widgets appended after [body] in the same content column.
  final List<Widget>? sections;
  final Widget? footer;
  final bool scrollable;
  final LockinPageContentWidth contentWidth;
  final LockinPageBottomClearance bottomClearance;

  double _contentMaxWidth() => switch (contentWidth) {
    LockinPageContentWidth.fluid => double.infinity,
    LockinPageContentWidth.reading => LockinLayout.readingMaxWidth,
    LockinPageContentWidth.data => LockinLayout.dataMaxWidth,
    LockinPageContentWidth.form => LockinLayout.formMaxWidth,
    LockinPageContentWidth.auth => LockinLayout.authMaxWidth,
  };

  double _bottomPadding(BuildContext context) {
    if (bottomClearance == LockinPageBottomClearance.navigation) {
      final measured = lockinNavigationMetricsOf(context).height;
      return measured + LockinSpacing.space6;
    }
    if (bottomClearance == LockinPageBottomClearance.fullScreen) {
      // The surrounding SafeArea already consumes the bottom system inset, so
      // only the documented 32px breathing room is added to scroll content.
      return LockinSpacing.space8;
    }
    return 0;
  }

  Widget _constrain(BuildContext context, Widget child, {Key? key}) {
    final layout = LockinLayout.of(context);
    final maxWidth = _contentMaxWidth();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: layout.pageMargin),
      child: Center(
        child: ConstrainedBox(
          key: key,
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final bottomPadding = _bottomPadding(context);
    final fullScreenSafeBottom =
        bottomClearance == LockinPageBottomClearance.fullScreen;

    final content = <Widget>[
      ?header,
      ?body,
    ];

    Widget bodyWidget;
    if (scrollable) {
      bodyWidget = CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(bottom: bottomPadding),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _constrain(
                  context,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: content,
                  ),
                  key: const ValueKey<String>('lockin_page_content'),
                ),
                if (sections != null)
                  _constrain(context, Column(children: sections!)),
              ]),
            ),
          ),
        ],
      );
    } else {
      bodyWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _constrain(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: content,
              ),
              key: const ValueKey<String>('lockin_page_content'),
            ),
          ),
        ],
      );
    }

    final footerWidget = footer == null
        ? null
        : SafeArea(
            top: false,
            bottom: fullScreenSafeBottom,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.canvas,
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: LockinLayout.of(context).pageMargin,
                  vertical: LockinSpacing.space3,
                ),
                child: footer,
              ),
            ),
          );

    return Scaffold(
      backgroundColor: colors.canvas,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        leading: appBarLeading,
        title: appBarTitle == null
            ? null
            : Text(
                appBarTitle!,
                style: typography.titleM.copyWith(color: colors.ink),
              ),
        actions: appBarActions == null
            ? null
            : [
                for (final action in appBarActions!)
                  Padding(
                    padding: const EdgeInsets.only(
                      right: LockinSpacing.space2,
                    ),
                    child: action,
                  ),
              ],
      ),
      body: footerWidget == null
          ? SafeArea(
              top: false,
              bottom: fullScreenSafeBottom,
              child: bodyWidget,
            )
          : SafeArea(
              top: false,
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: bodyWidget),
                  footerWidget,
                ],
              ),
            ),
    );
  }
}
