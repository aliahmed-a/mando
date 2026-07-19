import '../../../core/network/api_client.dart';
import '../../../core/network/paged_result.dart';
import 'models/notification.dart';
import 'models/unread_summary.dart';

class NotificationsApi {
  const NotificationsApi(this._client);

  final ApiClient _client;

  Future<PagedResult<AppNotification>> getNotifications({
    bool? isRead,
    int pageNumber = 1,
    int pageSize = 50,
  }) =>
      runApiCall(() async {
        final response = await _client.dio.get(
          '/notifications',
          queryParameters: {
            'pageNumber': pageNumber,
            'pageSize': pageSize,
            if (isRead != null) 'isRead': isRead,
          },
        );
        final envelope = response.data as Map<String, dynamic>;
        return PagedResult.fromJson(envelope['data'] as Map<String, dynamic>, AppNotification.fromJson);
      });

  Future<NotificationUnreadSummary> getUnreadSummary() => runApiCall(() async {
        final response = await _client.dio.get('/notifications/unread-summary');
        final envelope = response.data as Map<String, dynamic>;
        return NotificationUnreadSummary.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<AppNotification> markAsRead(String id) => runApiCall(() async {
        final response = await _client.dio.patch('/notifications/$id/read');
        final envelope = response.data as Map<String, dynamic>;
        return AppNotification.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<void> markAllAsRead() => runApiCall(() async {
        await _client.dio.patch('/notifications/read-all');
      });
}
