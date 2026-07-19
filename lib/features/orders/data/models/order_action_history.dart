import 'order.dart' show OrderStatus;

enum OrderActionType {
  submitted(1),
  cancelled(2);

  const OrderActionType(this.value);

  final int value;

  static OrderActionType fromValue(int value) => OrderActionType.values.firstWhere((e) => e.value == value);

  String get label => switch (this) {
        OrderActionType.submitted => 'Order Submitted',
        OrderActionType.cancelled => 'Order Cancelled',
      };
}

class OrderActionHistoryEntry {
  const OrderActionHistoryEntry({
    required this.id,
    required this.orderId,
    required this.actionType,
    required this.previousStatus,
    required this.newStatus,
    required this.performedByUserId,
    required this.performedByUserName,
    required this.balanceBeforeAction,
    required this.balanceAfterAction,
    required this.comment,
    required this.actionAtUtc,
  });

  final String id;
  final String orderId;
  final OrderActionType actionType;
  final OrderStatus? previousStatus;
  final OrderStatus newStatus;
  final String performedByUserId;
  final String performedByUserName;
  final double? balanceBeforeAction;
  final double? balanceAfterAction;
  final String? comment;
  final DateTime actionAtUtc;

  factory OrderActionHistoryEntry.fromJson(Map<String, dynamic> json) => OrderActionHistoryEntry(
        id: json['id'] as String,
        orderId: json['orderId'] as String,
        actionType: OrderActionType.fromValue(json['actionType'] as int),
        previousStatus: json['previousStatus'] == null ? null : OrderStatus.fromValue(json['previousStatus'] as int),
        newStatus: OrderStatus.fromValue(json['newStatus'] as int),
        performedByUserId: json['performedByUserId'] as String,
        performedByUserName: json['performedByUserName'] as String,
        balanceBeforeAction: (json['balanceBeforeAction'] as num?)?.toDouble(),
        balanceAfterAction: (json['balanceAfterAction'] as num?)?.toDouble(),
        comment: json['comment'] as String?,
        actionAtUtc: DateTime.parse(json['actionAtUtc'] as String),
      );
}
