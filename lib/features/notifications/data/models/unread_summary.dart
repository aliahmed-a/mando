class NotificationUnreadSummary {
  const NotificationUnreadSummary({
    required this.totalCount,
    required this.unreadCount,
    required this.latestUnreadCreatedAtUtc,
  });

  final int totalCount;
  final int unreadCount;
  final DateTime? latestUnreadCreatedAtUtc;

  factory NotificationUnreadSummary.fromJson(Map<String, dynamic> json) => NotificationUnreadSummary(
        totalCount: json['totalCount'] as int,
        unreadCount: json['unreadCount'] as int,
        latestUnreadCreatedAtUtc:
            json['latestUnreadCreatedAtUtc'] == null ? null : DateTime.parse(json['latestUnreadCreatedAtUtc'] as String),
      );
}
