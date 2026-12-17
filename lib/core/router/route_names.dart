// Route name and path constants for application navigation.

/// Static route identifier names.
abstract final class RouteNames {
  static const String today = 'today';
  static const String tasks = 'tasks';

  /// New task form route.
  static const String taskNew = 'task-new';

  /// Task edit route.
  static const String taskEdit = 'task-edit';

  /// New habit route.
  static const String habitNew = 'habit-new';

  /// Habit details and edit route.
  static const String habitEdit = 'habit-edit';
  static const String habits = 'habits';
  static const String stats = 'stats';
  static const String weeklyReview = 'weekly-review';
  static const String settings = 'settings';

  /// Full-screen focus session route.
  static const String focus = 'focus';

  /// Android app-blocking settings and app selection.
  static const String focusApps = 'focus-apps';

  /// Authentication-ready account routes.
  static const String login = 'login';
  static const String signUp = 'sign-up';
  static const String forgotPassword = 'forgot-password';
  static const String emailVerification = 'email-verification';

  /// Local profile and personalization route.
  static const String profile = 'profile';

  /// Smart calendar route.
  static const String calendar = 'calendar';

  /// Local accountability route.
  static const String accountability = 'accountability';

  /// Optional Study Hub and Money Manager routes.
  static const String moreTools = 'more-tools';
  static const String studyHub = 'study-hub';
  static const String moneyManager = 'money-manager';
}

/// Static URL route paths.
abstract final class RoutePaths {
  static const String today = '/today';
  static const String tasks = '/tasks';

  /// New task form path.
  static const String taskNew = 'new';

  /// Absolute new task form location.
  static const String taskNewPath = '/tasks/new';

  /// Task edit path.
  static const String taskId = ':id';

  /// Nested new habit path.
  static const String habitNewPath = 'new';

  /// Nested habit details path.
  static const String habitId = ':id';

  /// Absolute location of the new habit form.
  static const String habitNewLocation = '/habits/new';

  /// Builds the task edit location for [id].
  static String taskEditPath(String id) => '/tasks/$id';

  /// Builds a habit details location.
  static String habitEditPath(String id) => '/habits/$id';
  static const String habits = '/habits';
  static const String stats = '/stats';
  static const String weeklyReview = '/weekly-review';
  static const String settings = '/settings';

  /// Full-screen focus entry point.
  static const String focus = '/focus';

  /// Android app-blocking settings and app selection.
  static const String focusApps = '/focus/apps';

  /// Builds a focus route preselected for a task.
  static String focusForTask(String taskId) => '/focus?taskId=$taskId';

  /// Authentication-ready account routes.
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String emailVerification = '/email-verification';

  /// Local profile and gamification route.
  static const String profile = '/profile';

  /// Smart calendar route.
  static const String calendar = '/calendar';

  /// Local accountability route.
  static const String accountability = '/accountability';

  /// Optional Study Hub and Money Manager routes.
  static const String moreTools = '/more-tools';
  static const String studyHub = '/study-hub';
  static const String moneyManager = '/money-manager';
}
