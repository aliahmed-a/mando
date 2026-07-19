import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/dashboard_api.dart';
import '../../data/models/salesrep_dashboard_summary.dart';

final dashboardApiProvider = Provider<DashboardApi>((ref) {
  return DashboardApi(ref.watch(apiClientProvider));
});

final dashboardSummaryProvider = FutureProvider.autoDispose<SalesRepDashboardSummary>((ref) {
  return ref.watch(dashboardApiProvider).getMySummary();
});

/// Holds the summary as it was just before the most recent refresh, so the
/// dashboard can show a small delta badge on each stat card ("+1 since your
/// last action") without needing any historical data from the backend.
final previousDashboardSummaryProvider = StateProvider<SalesRepDashboardSummary?>((ref) => null);
