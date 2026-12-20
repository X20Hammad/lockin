// Deterministic in-memory analytics implementation.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/analytics_models.dart';
import '../domain/analytics_repository.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => DemoAnalyticsRepository(),
);

final class DemoAnalyticsRepository implements AnalyticsRepository {
  @override
  Future<AnalyticsSnapshot> load(AnalyticsRange range) async {
    final scale = switch (range) {
      AnalyticsRange.sevenDays => 1,
      AnalyticsRange.thirtyDays => 4,
      AnalyticsRange.ninetyDays => 11,
      AnalyticsRange.twelveMonths => 34,
    };
    AnalyticsMetric metric(
      String label,
      String description,
      int current,
      int previous,
    ) => AnalyticsMetric(
      label: label,
      description: description,
      current: current,
      previous: previous,
    );
    final metrics = [
      metric(
        'Registered users',
        'Total demo accounts',
        1240 * scale ~/ 34 + 120,
        1180 * scale ~/ 34 + 118,
      ),
      metric(
        'Active users',
        'Users active in period',
        684 * scale ~/ 34 + 90,
        620 * scale ~/ 34 + 88,
      ),
      metric(
        'New registrations',
        'Added in period',
        82 * scale ~/ 34 + 12,
        74 * scale ~/ 34 + 10,
      ),
      metric(
        'Tasks completed',
        'Completed demo tasks',
        4280 * scale ~/ 34 + 260,
        3980 * scale ~/ 34 + 250,
      ),
      metric(
        'Habits tracked',
        'Demo habit records',
        1920 * scale ~/ 34 + 180,
        1750 * scale ~/ 34 + 170,
      ),
      metric(
        'Focus sessions',
        'Completed sessions',
        1160 * scale ~/ 34 + 96,
        1040 * scale ~/ 34 + 92,
      ),
      metric(
        'Books saved',
        'Study Hub records',
        540 * scale ~/ 34 + 42,
        510 * scale ~/ 34 + 40,
      ),
      metric(
        'Challenges created',
        'Admin challenge definitions',
        38 * scale ~/ 34 + 4,
        31 * scale ~/ 34 + 4,
      ),
      metric(
        'Reports submitted',
        'Fictional reports',
        44 * scale ~/ 34 + 6,
        39 * scale ~/ 34 + 6,
      ),
      metric(
        'Feedback received',
        'Fictional feedback items',
        96 * scale ~/ 34 + 10,
        88 * scale ~/ 34 + 9,
      ),
    ];
    final labels = range == AnalyticsRange.twelveMonths
        ? const [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ]
        : range == AnalyticsRange.ninetyDays
        ? const [
            'W1',
            'W2',
            'W3',
            'W4',
            'W5',
            'W6',
            'W7',
            'W8',
            'W9',
            'W10',
            'W11',
            'W12',
            'W13',
          ]
        : range == AnalyticsRange.thirtyDays
        ? const ['W1', 'W2', 'W3', 'W4']
        : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final points = [
      for (var i = 0; i < labels.length; i++)
        AnalyticsPoint(
          labels[i],
          12 + i * 3 * scale ~/ 34 + scale + (i % 3) * 4,
        ),
    ];
    return AnalyticsSnapshot(
      range: range,
      metrics: metrics,
      registrations: points,
      activeUsers: [
        for (var i = 0; i < points.length; i++)
          AnalyticsPoint(points[i].label, 40 + i * 5 + scale),
      ],
      taskCompletion: [
        for (var i = 0; i < points.length; i++)
          AnalyticsPoint(points[i].label, 180 + i * 14 + scale * 3),
      ],
      habitActivity: [
        for (var i = 0; i < points.length; i++)
          AnalyticsPoint(points[i].label, 95 + i * 8 + scale),
      ],
      focusActivity: [
        for (var i = 0; i < points.length; i++)
          AnalyticsPoint(points[i].label, 70 + i * 6 + scale),
      ],
      featureUsage: [
        AnalyticsCategoryPoint('Tasks', 4280),
        AnalyticsCategoryPoint('Habits', 1920),
        AnalyticsCategoryPoint('Focus', 1160),
        AnalyticsCategoryPoint('Study Hub', 540),
        AnalyticsCategoryPoint('Money Manager', 760),
        AnalyticsCategoryPoint('Challenges', 38),
      ],
      reportCategories: const [
        AnalyticsCategoryPoint('Inappropriate', 7),
        AnalyticsCategoryPoint('User behavior', 9),
        AnalyticsCategoryPoint('Challenge', 8),
        AnalyticsCategoryPoint('Technical', 12),
        AnalyticsCategoryPoint('Spam', 6),
        AnalyticsCategoryPoint('Other', 2),
      ],
      reportPriorities: const [
        AnalyticsCategoryPoint('Low', 12),
        AnalyticsCategoryPoint('Medium', 16),
        AnalyticsCategoryPoint('High', 11),
        AnalyticsCategoryPoint('Critical', 5),
      ],
      reportStatuses: const [
        AnalyticsCategoryPoint('Open', 14),
        AnalyticsCategoryPoint('Under review', 9),
        AnalyticsCategoryPoint('Resolved', 18),
        AnalyticsCategoryPoint('Dismissed', 3),
      ],
      feedbackCategories: const [
        AnalyticsCategoryPoint('General', 14),
        AnalyticsCategoryPoint('Suggestions', 28),
        AnalyticsCategoryPoint('Bugs', 21),
        AnalyticsCategoryPoint('Experience', 24),
        AnalyticsCategoryPoint('Other', 9),
      ],
      feedbackRatings: const [
        AnalyticsCategoryPoint('1 star', 6),
        AnalyticsCategoryPoint('2 stars', 9),
        AnalyticsCategoryPoint('3 stars', 18),
        AnalyticsCategoryPoint('4 stars', 27),
        AnalyticsCategoryPoint('5 stars', 36),
      ],
      contentPublication: [
        for (var i = 0; i < points.length; i++)
          AnalyticsPoint(points[i].label, 2 + i % 4),
      ],
      challengeStatuses: const [
        AnalyticsCategoryPoint('Draft', 8),
        AnalyticsCategoryPoint('Upcoming', 6),
        AnalyticsCategoryPoint('Active', 12),
        AnalyticsCategoryPoint('Completed', 9),
        AnalyticsCategoryPoint('Archived', 3),
      ],
    );
  }
}
