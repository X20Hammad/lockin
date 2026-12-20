// Replaceable analytics repository contract.

import 'analytics_models.dart';

abstract interface class AnalyticsRepository {
  Future<AnalyticsSnapshot> load(AnalyticsRange range);
}
