// GoRouter configuration with demo protected-route handling.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/admin_auth_controller.dart';
import '../../features/auth/domain/admin_user.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/unauthorized_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/content/presentation/content_screen.dart';
import '../../features/challenges/presentation/challenge_screen.dart';
import '../../features/users/presentation/users_screen.dart';
import '../../features/users/presentation/user_detail_screen.dart';
import '../../features/shell/presentation/admin_shell.dart';
import '../widgets/admin_placeholder_page.dart';
import 'route_names.dart';

final adminRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(adminAuthControllerProvider);
  return GoRouter(
    initialLocation: AdminRoutes.dashboard,
    redirect: (context, state) {
      final authState = auth.value;
      final signedIn = authState?.isAuthenticated ?? false;
      if (state.uri.path == AdminRoutes.login) {
        return signedIn ? AdminRoutes.dashboard : null;
      }
      if (!signedIn) return AdminRoutes.login;
      if (state.uri.path == AdminRoutes.unauthorized) return null;

      final user = authState!.user!;
      final permission = switch (state.uri.path) {
        AdminRoutes.users => AdminPermission.viewUsers,
        AdminRoutes.content => AdminPermission.manageContent,
        AdminRoutes.challenges => AdminPermission.manageChallenges,
        AdminRoutes.reports => AdminPermission.reviewReports,
        AdminRoutes.analytics => AdminPermission.viewAnalytics,
        AdminRoutes.settings => AdminPermission.manageSystemSettings,
        _ => AdminPermission.viewDashboard,
      };
      if (!user.hasPermission(permission)) {
        return AdminRoutes.unauthorized;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AdminRoutes.login,
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: AdminRoutes.unauthorized,
        builder: (context, state) => const UnauthorizedScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: AdminRoutes.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: AdminRoutes.users,
            builder: (context, state) => const UsersScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) =>
                    UserDetailScreen(userId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: AdminRoutes.content,
            builder: (context, state) => const ContentScreen(),
          ),
          GoRoute(
            path: AdminRoutes.challenges,
            builder: (context, state) => const ChallengeScreen(),
          ),
          GoRoute(
            path: AdminRoutes.reports,
            builder: (context, state) => const AdminPlaceholderPage(
              title: 'Reports & Feedback',
              subtitle: 'Review product reports and user feedback',
              icon: Icons.report_gmailerrorred_outlined,
            ),
          ),
          GoRoute(
            path: AdminRoutes.analytics,
            builder: (context, state) => const AdminPlaceholderPage(
              title: 'Analytics',
              subtitle: 'Future engagement and feature analytics',
              icon: Icons.query_stats_outlined,
            ),
          ),
          GoRoute(
            path: AdminRoutes.monitoring,
            builder: (context, state) => const AdminPlaceholderPage(
              title: 'System Monitoring',
              subtitle: 'Demo service and platform status',
              icon: Icons.monitor_heart_outlined,
            ),
          ),
          GoRoute(
            path: AdminRoutes.settings,
            builder: (context, state) => const AdminSettingsPage(),
          ),
        ],
      ),
    ],
  );
});
