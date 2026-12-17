// Desktop-first responsive shell for the Lockin Admin app.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../auth/application/admin_auth_controller.dart';
import '../../auth/domain/admin_user.dart';
import '../../settings/application/admin_theme_controller.dart';

class AdminShell extends ConsumerWidget {
  const AdminShell({required this.child, super.key});

  final Widget child;

  static const destinations = <(String, IconData, String)>[
    ('Dashboard', Icons.dashboard_outlined, AdminRoutes.dashboard),
    ('Users', Icons.people_outline, AdminRoutes.users),
    ('Content', Icons.library_books_outlined, AdminRoutes.content),
    ('Challenges', Icons.emoji_events_outlined, AdminRoutes.challenges),
    ('Reports', Icons.report_gmailerrorred_outlined, AdminRoutes.reports),
    ('Analytics', Icons.query_stats_outlined, AdminRoutes.analytics),
    ('Monitoring', Icons.monitor_heart_outlined, AdminRoutes.monitoring),
    ('Settings', Icons.settings_outlined, AdminRoutes.settings),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 980;
    final tablet = width >= 680;
    final auth = ref.watch(adminAuthControllerProvider).value;
    final user = auth?.user;
    final location = GoRouterState.of(context).uri.path;

    final sidebar = _AdminSidebar(
      location: location,
      user: user,
      collapsed: false,
    );
    final drawer = Drawer(
      width: 280,
      child: _AdminSidebar(location: location, user: user),
    );

    return Scaffold(
      drawer: desktop ? null : drawer,
      appBar: AppBar(
        automaticallyImplyLeading: !desktop,
        title: Row(
          children: [
            if (desktop)
              const Text(
                'Lockin',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            const Spacer(),
            IconButton(
              tooltip: 'Theme',
              onPressed: () => _cycleTheme(context, ref),
              icon: const Icon(Icons.brightness_6_outlined),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'logout') {
                  await ref.read(adminAuthControllerProvider.notifier).logout();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'profile',
                  enabled: false,
                  child: Text('Demo administrator'),
                ),
                PopupMenuItem(value: 'logout', child: Text('Log out')),
              ],
              child: CircleAvatar(
                radius: 18,
                child: Text(
                  user?.displayName.substring(0, 1).toUpperCase() ?? 'A',
                ),
              ),
            ),
          ],
        ),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (desktop) SizedBox(width: tablet ? 260 : 220, child: sidebar),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PageHeader(location: location),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: KeyedSubtree(key: ValueKey(location), child: child),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _cycleTheme(BuildContext context, WidgetRef ref) async {
    final current = ref.read(adminThemeControllerProvider);
    final next = switch (current) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    await ref.read(adminThemeControllerProvider.notifier).select(next);
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({
    required this.location,
    required this.user,
    this.collapsed = false,
  });

  final String location;
  final AdminUser? user;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(right: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [scheme.primary, scheme.secondary],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Lockin Admin',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          user?.role.name ?? 'Demo',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final destination in AdminShell.destinations)
                    _SidebarItem(
                      label: destination.$1,
                      icon: destination.$2,
                      route: destination.$3,
                      selected: location == destination.$3,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.route,
    required this.selected,
  });

  final String label;
  final IconData icon;
  final String route;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? scheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.go(route),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? scheme.primary : scheme.onSurface,
                    ),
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

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final title = switch (location) {
      AdminRoutes.users => 'Users',
      AdminRoutes.content => 'Content Management',
      AdminRoutes.challenges => 'Challenges',
      AdminRoutes.reports => 'Reports & Feedback',
      AdminRoutes.analytics => 'Analytics',
      AdminRoutes.monitoring => 'System Monitoring',
      AdminRoutes.settings => 'Settings',
      _ => 'Dashboard',
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Administration / $title',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 2),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    );
  }
}
