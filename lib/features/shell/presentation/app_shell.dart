// Main scaffold with a custom animated five-destination navigation surface.

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';

/// Navigation shell wrapping the five persistent feature tabs.
class AppShell extends StatelessWidget {
  /// The StatefulNavigationShell passed by GoRouter.
  const AppShell({super.key, required this.navigationShell});

  /// The indexed navigation state managed by GoRouter.
  final StatefulNavigationShell navigationShell;

  static const _destinations = <(IconData, IconData, String)>[
    (Icons.space_dashboard_outlined, Icons.space_dashboard_rounded, 'Today'),
    (Icons.checklist_rounded, Icons.checklist, 'Tasks'),
    (Icons.loop_rounded, Icons.loop, 'Habits'),
    (Icons.insights_outlined, Icons.insights, 'Stats'),
    (Icons.tune_rounded, Icons.tune, 'Settings'),
  ];

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(
          AppConstants.spacing12,
          0,
          AppConstants.spacing12,
          AppConstants.spacing8,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppConstants.radius16),
          border: Border.all(color: scheme.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: AppConstants.navigationBarHeight,
            child: Row(
              children: [
                for (var index = 0; index < _destinations.length; index++)
                  Expanded(
                    child: _NavigationItem(
                      destination: _destinations[index],
                      selected: navigationShell.currentIndex == index,
                      reduceMotion: reduceMotion,
                      onTap: () => _onDestinationSelected(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.destination,
    required this.selected,
    required this.reduceMotion,
    required this.onTap,
  });

  final (IconData, IconData, String) destination;
  final bool selected;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = reduceMotion ? Duration.zero : AppConstants.durationMedium;
    return Semantics(
      button: true,
      selected: selected,
      label: destination.$3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacing2),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppConstants.radius12),
            onTap: onTap,
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(
                vertical: AppConstants.spacing8,
              ),
              decoration: BoxDecoration(
                gradient: selected
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [scheme.primary, scheme.secondary],
                      )
                    : null,
                borderRadius: BorderRadius.circular(AppConstants.radius12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedScale(
                    duration: duration,
                    scale: selected ? 1.06 : 1,
                    curve: Curves.easeOutBack,
                    child: Icon(
                      selected ? destination.$2 : destination.$1,
                      size: AppConstants.iconMedium,
                      color: selected
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacing2),
                  AnimatedDefaultTextStyle(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    style: Theme.of(context).textTheme.labelSmall!.copyWith(
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                    ),
                    child: Text(destination.$3, maxLines: 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
