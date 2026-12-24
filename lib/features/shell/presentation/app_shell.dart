// Main scaffold with a flat five-destination navigation surface.

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_layout.dart';
import '../../../core/widgets/lockin_page.dart';

/// Navigation shell wrapping the five persistent feature tabs.
class AppShell extends StatelessWidget {
  /// The StatefulNavigationShell passed by GoRouter.
  const AppShell({super.key, required this.navigationShell});

  /// The indexed navigation state managed by GoRouter.
  final StatefulNavigationShell navigationShell;

  static const _destinations = <(IconData, IconData, String)>[
    (Icons.space_dashboard_outlined, Icons.space_dashboard, 'Today'),
    (Icons.checklist_outlined, Icons.checklist, 'Tasks'),
    (Icons.loop_outlined, Icons.loop, 'Habits'),
    (Icons.insights_outlined, Icons.insights, 'Stats'),
    (Icons.tune_outlined, Icons.tune, 'Settings'),
  ];

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return LockinNavigationMetricsScope(
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: LockinNavigationHeightReporter(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.navBackground,
              border: Border(top: BorderSide(color: colors.navBorder)),
            ),
            child: SafeArea(
              top: false,
              // Shrink-wrap height so the bar cannot absorb the Scaffold body.
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: LockinDimensions.bottomNavigationMinHeight,
                    maxWidth: LockinLayout.bottomNavigationMaxWidth,
                  ),
                  child: NavigationBar(
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: _onDestinationSelected,
                    destinations: [
                      for (final destination in _destinations)
                        NavigationDestination(
                          icon: Icon(destination.$1),
                          selectedIcon: Icon(destination.$2),
                          label: destination.$3,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
