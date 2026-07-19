enum NotificationType {
  paymentSubmitted(1),
  paymentApproved(2),
  paymentRejected(3),
  paymentReversed(4);

  const NotificationType(this.value);

  final int value;

  static NotificationType fromValue(int value) => NotificationType.values.firstWhere((e) => e.value == value);
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAtUtc,
    required this.readAtUtc,
    required this.paymentId,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAtUtc;
  final DateTime? readAtUtc;
  final String? paymentId;

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        type: NotificationType.fromValue(json['type'] as int),
        title: json['title'] as String,
        message: json['message'] as String,
        isRead: json['isRead'] as bool,
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
        readAtUtc: json['readAtUtc'] == null ? null : DateTime.parse(json['readAtUtc'] as String),
        paymentId: json['paymentId'] as String?,
      );
}
