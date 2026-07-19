import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/models/notification.dart';
import '../../data/models/unread_summary.dart';
import '../../data/notifications_api.dart';

final notificationsApiProvider = Provider<NotificationsApi>((ref) {
  return NotificationsApi(ref.watch(apiClientProvider));
});

final notificationsHistoryProvider = FutureProvider.autoDispose<List<AppNotification>>((ref) async {
  final result = await ref.watch(notificationsApiProvider).getNotifications();
  return result.items;
});

final unreadSummaryProvider = FutureProvider.autoDispose<NotificationUnreadSummary>((ref) async {
  return ref.watch(notificationsApiProvider).getUnreadSummary();
});
