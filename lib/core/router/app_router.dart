// Application router configuration utilizing GoRouter with stateful shell navigation.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/habits/presentation/habits_screen.dart';
import '../../features/habits/presentation/habit_form_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/stats/presentation/stats_screen.dart';
import '../../features/tasks/presentation/tasks_screen.dart';
import '../../features/tasks/presentation/task_form_screen.dart';
import '../../features/today/presentation/today_screen.dart';
import '../../features/focus/presentation/focus_screen.dart';
import '../../features/focus/presentation/focus_apps_screen.dart';
import '../../features/weekly_review/presentation/weekly_review_screen.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/application/auth_route_guard.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/auth/presentation/email_verification_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/calendar/presentation/calendar_screen.dart';
import '../domain/calendar_date.dart';
import '../../features/accountability/presentation/accountability_screen.dart';
import '../../features/more_tools/presentation/more_tools_screen.dart';
import '../../features/study_hub/presentation/study_hub_screen.dart';
import '../../features/money_manager/presentation/money_manager_screen.dart';
import 'route_names.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

CustomTransitionPage<void> _lockinRoutePage({
  required GoRouterState state,
  required Widget child,
}) => CustomTransitionPage<void>(
  key: state.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 220),
  reverseTransitionDuration: const Duration(milliseconds: 180),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.018),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  },
);

/// Provider exposing the application's central [GoRouter] configuration.
final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RoutePaths.today,
    redirect: (context, state) =>
        AuthRouteGuard.redirect(auth: auth, state: state),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          // 1. Today Tab Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.today,
                name: RouteNames.today,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: TodayScreen()),
                routes: const [
                  // Nested routes under Today will be added here in future modules
                ],
              ),
            ],
          ),
          // 2. Tasks Tab Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.tasks,
                name: RouteNames.tasks,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: TasksScreen()),
                routes: [
                  GoRoute(
                    path: RoutePaths.taskNew,
                    name: RouteNames.taskNew,
                    parentNavigatorKey: _rootNavigatorKey,
                    pageBuilder: (context, state) {
                      final due = state.uri.queryParameters['due'];
                      return _lockinRoutePage(
                        state: state,
                        child: TaskFormScreen(
                          initialDueDate: due == null
                              ? null
                              : (() {
                                  try {
                                    return CalendarDate.parse(due);
                                  } on FormatException {
                                    return null;
                                  }
                                })(),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: RoutePaths.taskId,
                    name: RouteNames.taskEdit,
                    parentNavigatorKey: _rootNavigatorKey,
                    pageBuilder: (context, state) => _lockinRoutePage(
                      state: state,
                      child: TaskFormScreen(taskId: state.pathParameters['id']),
                    ),
                  ),
                ],
              ),
            ],
          ),
          // 3. Habits Tab Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.habits,
                name: RouteNames.habits,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: HabitsScreen()),
                routes: [
                  GoRoute(
                    path: RoutePaths.habitNewPath,
                    name: RouteNames.habitNew,
                    parentNavigatorKey: _rootNavigatorKey,
                    pageBuilder: (context, state) => _lockinRoutePage(
                      state: state,
                      child: const HabitFormScreen(),
                    ),
                  ),
                  GoRoute(
                    path: RoutePaths.habitId,
                    name: RouteNames.habitEdit,
                    parentNavigatorKey: _rootNavigatorKey,
                    pageBuilder: (context, state) => _lockinRoutePage(
                      state: state,
                      child: HabitFormScreen(
                        habitId: state.pathParameters['id'],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          // 4. Stats Tab Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.stats,
                name: RouteNames.stats,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: StatsScreen()),
                routes: const [
                  // Nested routes under Stats will be added here in future modules
                ],
              ),
            ],
          ),
          // 5. Settings Tab Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.settings,
                name: RouteNames.settings,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: SettingsScreen()),
                routes: const [
                  // Nested routes under Settings will be added here in future modules
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: RoutePaths.focus,
        name: RouteNames.focus,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: FocusScreen(taskId: state.uri.queryParameters['taskId']),
          transitionDuration: const Duration(milliseconds: 280),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.disableAnimationsOf(context)) return child;
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.025),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: RoutePaths.focusApps,
        name: RouteNames.focusApps,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const FocusAppsScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _lockinRoutePage(state: state, child: const LoginScreen()),
      ),
      GoRoute(
        path: RoutePaths.signUp,
        name: RouteNames.signUp,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _lockinRoutePage(state: state, child: const SignUpScreen()),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        name: RouteNames.forgotPassword,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _lockinRoutePage(state: state, child: const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: RoutePaths.emailVerification,
        name: RouteNames.emailVerification,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _lockinRoutePage(
          state: state,
          child: const EmailVerificationScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profile,
        name: RouteNames.profile,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _lockinRoutePage(state: state, child: const ProfileScreen()),
      ),
      GoRoute(
        path: RoutePaths.calendar,
        name: RouteNames.calendar,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const CalendarScreen(),
          transitionDuration: const Duration(milliseconds: 220),
          reverseTransitionDuration: const Duration(milliseconds: 180),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.disableAnimationsOf(context)) return child;
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: RoutePaths.accountability,
        name: RouteNames.accountability,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AccountabilityScreen(),
      ),
      GoRoute(
        path: RoutePaths.moreTools,
        name: RouteNames.moreTools,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MoreToolsScreen(),
      ),
      GoRoute(
        path: RoutePaths.studyHub,
        name: RouteNames.studyHub,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const StudyHubScreen(),
      ),
      GoRoute(
        path: RoutePaths.moneyManager,
        name: RouteNames.moneyManager,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MoneyManagerScreen(),
      ),
      GoRoute(
        path: RoutePaths.weeklyReview,
        name: RouteNames.weeklyReview,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const WeeklyReviewScreen(),
          transitionDuration: const Duration(milliseconds: 240),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.disableAnimationsOf(context)) return child;
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      ),
    ],
  );
});
